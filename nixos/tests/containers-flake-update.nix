# Imperative flake containers: `nixos-container create --flake` and `update`,
# including two updates that overlap in one working directory.
#
# The containers' flakes are stubs. nixos-container reads only lib.version,
# config.boot.isNspawnContainer and config.system.build.toplevel from them, so
# naming each toplevel after its container shows which system a profile got.
{ config, lib, ... }:
{
  name = "containers-flake-update";

  nodes.machine =
    { config, pkgs, ... }:
    {
      boot.enableContainers = true;

      # Isolate the VM's store image so nix-collect-garbage only sees the VM's
      # closure instead of the host's /nix/store when running unsandboxed.
      virtualisation.useNixStoreImage = true;
      virtualisation.writableStore = true;

      nix.enable = true; # disabled by default. See all-tests.nix / tag(no-nix-by-default)
      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        substituters = [ ];
        flake-registry = "";
      };

      # Put in front of nix on PATH. When $HOLD_AFTER_BUILD names a file,
      # it waits after `nix build` returns until that file exists, so the
      # test decides when a nixos-container run continues past its build.
      # It creates "$HOLD_AFTER_BUILD.held" once it is waiting.
      environment.etc."hold-nix/nix".source = pkgs.writeShellScript "nix" ''
        is_build=0
        for arg in "$@"; do
          case "$arg" in
            --) break ;;
            build) is_build=1; break ;;
          esac
        done
        if [ "$is_build" = 1 ]; then
          ${lib.getExe config.nix.package} "$@"
          rc=$?
          if [ -n "''${HOLD_AFTER_BUILD:-}" ]; then
            ${pkgs.coreutils}/bin/touch "$HOLD_AFTER_BUILD.held"
            while [ ! -e "$HOLD_AFTER_BUILD" ]; do ${pkgs.coreutils}/bin/sleep 0.1; done
          fi
          exit $rc
        fi
        exec ${lib.getExe config.nix.package} "$@"
      '';
    };

  testScript = ''
    import json
    import shlex

    def write_flake(name, gen, build=None):
        build = build or f"echo {name} {gen}"
        d = f"/root/flakes/{name}"
        flake = (
            "{\n"
            "  outputs = { self }: {\n"
            "    nixosConfigurations.container = {\n"
            '      lib.version = "${lib.trivial.release}";\n'
            "      config.boot.isNspawnContainer = true;\n"
            "      config.system.build.toplevel = derivation {\n"
            f'        name = "system-{name}-{gen}";\n'
            '        system = "${config.nodes.machine.nixpkgs.hostPlatform.system}";\n'
            '        builder = "/bin/sh";\n'
            f'        args = [ "-c" {json.dumps(build + " > $out")} ];\n'
            "      };\n"
            "    };\n"
            "  };\n"
            "}\n"
        )
        machine.succeed(
            f"mkdir -p {d} && rm -f {d}/flake.lock && printf '%s' {shlex.quote(flake)} > {d}/flake.nix"
        )

    def profile(name):
        return machine.succeed(f"readlink -f /nix/var/nix/profiles/per-container/{name}/system").strip()

    def start_nixos_container(unit, args, cwd, hold=""):
        machine.succeed(
            f"mkdir -p {cwd} && systemd-run --no-block --unit={unit} --working-directory={cwd} "
            f"--setenv=PATH=/etc/hold-nix:/run/current-system/sw/bin --setenv=HOLD_AFTER_BUILD={hold} "
            f"--property=Type=oneshot --property=RemainAfterExit=yes nixos-container {args}"
        )

    def fails_with(command, message):
        status, output = machine.execute(f"cd /root && {command} 2>&1")
        assert status != 0 and message in output, f"{command}: status {status}\n{output}"

    def result_of(unit):
        machine.wait_until_succeeds(
            f"systemctl show -P ActiveState {unit} | grep -Eq '^(active|failed)$'", timeout=120
        )
        return machine.succeed(f"systemctl show -P Result {unit}").strip()

    machine.wait_for_unit("multi-user.target")

    with subtest("create builds into the profile and leaves nothing in the working directory"):
        for name in ["a", "b"]:
            write_flake(name, 1)
            machine.succeed(f"mkdir -p /root/create && cd /root/create && nixos-container create {name} --flake path:/root/flakes/{name}#container")
            assert f"system-{name}-1" in profile(name), profile(name)
        machine.succeed("[ -z \"$(ls -A /root/create)\" ]")

    with subtest("concurrent updates in one working directory keep their own systems"):
        write_flake("a", 2)
        write_flake("b", 2)
        # a finishes its build and is held; b runs start to finish in the same
        # directory; then a continues. Each profile must end up with its own
        # system.
        start_nixos_container("update-a", "update a", "/root/shared", hold="/root/release-a")
        machine.wait_for_file("/root/release-a.held")
        start_nixos_container("update-b", "update b", "/root/shared")
        assert result_of("update-b") == "success"
        machine.succeed("touch /root/release-a")
        assert result_of("update-a") == "success"
        assert "system-a-2" in profile("a"), profile("a")
        assert "system-b-2" in profile("b"), profile("b")
        machine.succeed("[ -z \"$(ls -A /root/shared)\" ]")

    with subtest("a failed update keeps the old profile; a failed create leaves no container"):
        write_flake("a", 3, build="false")
        fails_with("nixos-container update a", "failed to build container from flake")
        assert "system-a-2" in profile("a"), profile("a")
        write_flake("c", 1, build="false")
        fails_with("nixos-container create c --flake path:/root/flakes/c#container", "failed to build container from flake")
        machine.fail("test -e /etc/nixos-containers/c.conf")
        machine.fail("test -e /nix/var/nix/profiles/per-container/c")

    with subtest("garbage collection keeps each container's system, during and after an update"):
        # Control: a build nothing roots is collected.
        write_flake("z", 1)
        machine.succeed("nix build --no-link path:/root/flakes/z#nixosConfigurations.container.config.system.build.toplevel")
        machine.succeed("ls -d /nix/store/*-system-z-1")
        machine.succeed("nix-collect-garbage")
        machine.fail("ls -d /nix/store/*-system-z-1")

        write_flake("a", 4)
        # Collect while the update is held just after its build, then again
        # once it has finished.
        start_nixos_container("gc-update-a", "update a", "/root/gc", hold="/root/release-gc")
        machine.wait_for_file("/root/release-gc.held")
        assert "system-a-4" in profile("a"), profile("a")
        machine.succeed('[ -z "$(ls -A /root/gc)" ]')
        machine.succeed("nix-collect-garbage")
        machine.succeed("ls -d /nix/store/*-system-a-4")
        machine.succeed("touch /root/release-gc")
        assert result_of("gc-update-a") == "success"
        machine.succeed("nix-collect-garbage")
        assert "system-a-4" in profile("a"), profile("a")
        for name in ["a", "b"]:
            machine.succeed(f"test -e {profile(name)}")

    with subtest("update succeeds from a read-only working directory"):
        write_flake("a", 5)
        machine.succeed("mkdir -p /root/ro && mount --bind /root/ro /root/ro && mount -o remount,ro,bind /root/ro")
        try:
            # Control: root itself cannot write into a read-only bind mount.
            machine.fail("touch /root/ro/probe")
            machine.succeed("cd /root/ro && nixos-container update a")
            assert "system-a-5" in profile("a"), profile("a")
        finally:
            machine.succeed("umount /root/ro")

    with subtest("--flake together with --system-path is refused"):
        fails_with(
            "nixos-container create d --flake path:/root/flakes/b#container --system-path /run/current-system",
            "--flake and --system-path are mutually incompatible",
        )
        machine.fail("test -e /etc/nixos-containers/d.conf")
  '';
}
