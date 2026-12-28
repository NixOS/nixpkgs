{ lib, pkgs, ... }:

let
  initialRootHashedPassword = "$y$j9T$6ueoTO5y7vvFsGvpQJEEa.$vubxgBiMnkTCtRtPD3hNiZHa7Nm1WsJeE9QomYqSRXB";

  evalSystem =
    module:
    (import ../lib/eval-config.nix {
      system = null;
      modules = [
        ../modules/profiles/minimal.nix
        module
        (
          { config, ... }:
          {
            nixpkgs.pkgs = pkgs;
            system.stateVersion = config.system.nixos.release;

            services.userborn.enable = lib.mkDefault true;
            users.users = {
              root.initialHashedPassword = initialRootHashedPassword;
              sysuser = {
                isSystemUser = true;
                group = "sysusers";
              };
            };
            users.groups.sysusers = { };
          }
        )
      ];
    }).config.system.build.toplevel;

  nspawnGuest = {
    boot.isNspawnContainer = true;
    boot.loader.initScript.enable = true;
    networking.useHostResolvConf = false;
  };

  bootableDisk = {
    boot.loader.grub.enable = false;
    fileSystems."/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };
  };

  buildInChroot = pkgs.writeText "build-in-chroot.nix" ''
    derivation {
      name = "built-in-chroot";
      builder = "/bin/sh";
      args = [ "-c" "echo built > $out" ];
      system = builtins.currentSystem;
      preferLocalBuild = true;
    }
  '';

  systems = {
    default = evalSystem {
      imports = [ nspawnGuest ];
      users.users.alice.isNormalUser = true;
    };
    sysusers = evalSystem {
      imports = [ nspawnGuest ];
      services.userborn.enable = false;
      systemd.sysusers.enable = true;
    };
    relocated = evalSystem {
      imports = [ nspawnGuest ];
      services.userborn.passwordFilesLocation = "/var/lib/nixos";
    };
    lix = evalSystem {
      imports = [ nspawnGuest ];
      nix.package = pkgs.lix;
    };
    mutable-overlay = evalSystem {
      imports = [ bootableDisk ];
      system.etc.overlay.enable = true;
      users.users.alice.isNormalUser = true;
    };
    immutable-etc = evalSystem {
      imports = [ bootableDisk ];
      system.etc.overlay = {
        enable = true;
        mutable = false;
      };
    };
  };
in

{
  name = "userborn-install";

  meta.maintainers = with lib.maintainers; [ nikstur ];

  nodes.machine = {
    nix.enable = true;
    nix.settings.substituters = lib.mkForce [ ];
    boot.kernelModules = [
      "erofs"
      "loop"
      "overlay"
    ];
    virtualisation.additionalPaths = lib.attrValues systems;
    virtualisation.diskSize = 12288;
  };

  testScript = ''
    systems = {
      ${lib.concatMapAttrsStringSep "\n  " (name: system: ''"${name}": "${system}",'') systems}
    }

    def root_of(name):
      return f"/var/lib/machines/{name}"

    def install(name):
      root = root_of(name)
      machine.succeed(f"mkdir --parents --mode=0755 {root}")
      output = machine.succeed(
        f"nixos-install --root {root} --system {systems[name]} --no-channel-copy --no-root-passwd 2>&1"
      )
      print(output)
      return output

    def enter(name, command):
      return machine.succeed(f"nixos-enter --root {root_of(name)} --silent -c '{command}'")

    def first_boot(name):
      machine.succeed(f"systemd-run --unit={name} systemd-nspawn --machine={name} --directory={root_of(name)} /sbin/init")
      machine.wait_until_succeeds(f"systemctl --machine={name} is-active multi-user.target")
      machine.succeed(f"grep '^sysuser:' {root_of(name)}/etc/passwd")

    def shutdown(name):
      machine.succeed(f"machinectl stop {name}")
      machine.wait_until_fails(f"machinectl status {name}")

    def root_password(name):
      return machine.succeed(f"grep '^root:' {root_of(name)}/etc/shadow").split(":")[1]

    machine.wait_for_unit("multi-user.target")
    machine.succeed("mkdir --parents /var/lib/machines && chmod 0755 /var/lib/machines")

    for name in systems:
      with subtest(f"{name}: root only exists inside nixos-enter"):
        install(name)
        t.assertEqual("root\n", enter(name, "whoami"))
        machine.fail(f"nixos-enter --root {root_of(name)} -c false")
        for location in ["etc", ".rw-etc/upper", "var/lib/nixos", "var/lib/nixos/etc"]:
          for file in ["passwd", "group", "shadow"]:
            machine.fail(f"test -s {root_of(name)}/{location}/{file}")
        t.assertEqual("700", machine.succeed(f"stat --format=%a {root_of(name)}/root").strip())

    for name in ["relocated", "immutable-etc"]:
      with subtest(f"{name}: nixos-install does not ask for a root password that would be lost"):
        output = machine.succeed(
          f"timeout 60 script --quiet --return --command 'nixos-install --root {root_of(name)} --system {systems[name]} --no-channel-copy --no-bootloader' /dev/null < /dev/null 2>&1"
        )
        t.assertIn("not setting a root password", output)
        t.assertNotIn("New password", output)

    for name in ["default", "sysusers", "lix"]:
      with subtest(f"{name}: sandboxed builds work before the first boot"):
        root = root_of(name)
        # The sandbox needs the root of the chroot to be a mount point.
        machine.succeed(f"mount --bind {root} {root}")
        machine.succeed(f"cp ${buildInChroot} {root}/build.nix")
        enter(name, "nix-build --no-out-link --option substitute false /build.nix")
        machine.succeed(f"umount {root}")

    with subtest("Files are never given to a placeholder uid"):
      root = root_of("default")
      machine.succeed(f"touch {root}/owned")
      enter("default", "chown alice:users /owned")
      t.assertEqual("0:100", machine.succeed(f"stat --format=%u:%g {root}/owned").strip())
      enter("default", "chown nixbld1 /owned")
      t.assertEqual("30001", machine.succeed(f"stat --format=%u {root}/owned").strip())

    with subtest("Concurrent sessions do not affect each other"):
      machine.succeed(
        f"systemd-run --unit=first-session --setenv=PATH=$PATH nixos-enter --root {root} -c 'touch /started; until test -e /continue; do sleep 0.1; done; whoami > /users; id --name --user alice >> /users; touch /finished'"
      )
      machine.wait_for_file(f"{root}/started")
      t.assertEqual("root\n", enter("default", "whoami"))
      machine.succeed(f"touch {root}/continue")
      machine.wait_for_file(f"{root}/finished")
      t.assertEqual("root\nalice\n", machine.succeed(f"cat {root}/users"))

    with subtest("mutable-overlay: password of a normal user is kept"):
      enter("mutable-overlay", "printf \"hunter2\\nhunter2\\n\" | passwd alice")
      machine.succeed(f"grep '^alice:[$]y[$]' {root_of('mutable-overlay')}/.rw-etc/upper/shadow")

    for name in ["default", "sysusers"]:
      root = root_of(name)

      with subtest(f"{name}: configured initial root password is applied on first boot"):
        first_boot(name)
        t.assertEqual("${initialRootHashedPassword}", root_password(name))
        shutdown(name)

      with subtest(f"{name}: entering a booted system does not touch its users"):
        checksum = f"sha256sum {root}/etc/passwd {root}/etc/group {root}/etc/shadow"
        before = machine.succeed(checksum)
        enter(name, "id sysuser")
        t.assertEqual(before, machine.succeed(checksum))

      with subtest(f"{name}: root password set during the installation survives the first boot"):
        machine.succeed(f"rm --force {root}/etc/passwd {root}/etc/group {root}/etc/shadow {root}/etc/gshadow {root}/etc/previous-userborn.json")
        enter(name, "printf \"hunter2\\nhunter2\\n\" | passwd")
        machine.fail(f"test -s {root}/etc/passwd")
        t.assertEqual("0", machine.succeed(f"stat --format=%a {root}/etc/shadow").strip())
        installed = root_password(name)
        t.assertNotEqual("${initialRootHashedPassword}", installed)
        enter(name, "whoami")
        t.assertEqual(installed, root_password(name))
        first_boot(name)
        t.assertEqual(installed, root_password(name))
        shutdown(name)

    with subtest("Password of a normal user can be set before the first boot"):
      root = root_of("default")
      machine.succeed(f"rm --force {root}/etc/passwd {root}/etc/group {root}/etc/shadow {root}/etc/previous-userborn.json")
      enter("default", "printf \"hunter2\\nhunter2\\n\" | passwd alice")
      machine.fail(f"test -s {root}/etc/passwd")
      installed = machine.succeed(f"grep '^alice:' {root}/etc/shadow").split(":")[1]
      t.assertTrue(installed.startswith("$y$"))
      first_boot("default")
      t.assertEqual(installed, machine.succeed(f"grep '^alice:' {root}/etc/shadow").split(":")[1])
      t.assertEqual("${initialRootHashedPassword}", root_password("default"))
      t.assertIn("alice:x:1000:100:", machine.succeed(f"cat {root}/etc/passwd"))
      shutdown("default")

    with subtest("Calamares can set password hashes before the first boot"):
      machine.succeed(f"rm --force {root}/etc/passwd {root}/etc/group {root}/etc/shadow {root}/etc/previous-userborn.json")
      for entry in ["alice:${initialRootHashedPassword}", "root:!"]:
        machine.succeed(f"echo '{entry}' | nixos-enter --root {root} --command 'chpasswd --encrypted'")
      machine.fail(f"test -s {root}/etc/passwd")
      first_boot("default")
      shadow = machine.succeed(f"cat {root}/etc/shadow")
      t.assertIn("alice:${initialRootHashedPassword}:", shadow)
      t.assertIn("root:!:", shadow)
      shutdown("default")

    with subtest("Killing nixos-enter does not leave temporary users behind"):
      machine.succeed(f"rm --force {root}/etc/passwd {root}/etc/group {root}/etc/shadow {root}/etc/previous-userborn.json")
      machine.succeed(f"systemd-run --unit=killed-enter --setenv=PATH=$PATH nixos-enter --root {root} -c 'touch /entered; sleep infinity'")
      machine.wait_for_file(f"{root}/entered")
      machine.succeed("systemctl kill --signal=KILL killed-enter.service")
      t.assertEqual("", machine.succeed(f"cat {root}/etc/passwd {root}/etc/group"))
      t.assertEqual("root\n", enter("default", "whoami"))
  '';
}
