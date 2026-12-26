# VM test: the NixOS module installs ClamUI, polkit maps the policy to the
# helper in the same store path, and the helper keeps its protocol and
# PKEXEC_UID checks and refuses to write NixOS-managed ClamAV files. Small
# probes built from the same derivation read a protected file the way the GUI
# does (trust check of the store helper, pkexec wrapper and polkit), read the
# module's linked configuration, and run the administrator tasks that need
# system tools from the NixOS system generation.
{ lib, ... }:
{
  name = "clamui";
  meta.maintainers = with lib.maintainers; [ Pdzly ];

  nodes.machine =
    { pkgs, ... }:
    {
      programs.clamui.enable = true;
      programs.clamui.package = pkgs.clamui.overrideAttrs (old: {
        cargoBuildFlags = old.cargoBuildFlags ++ [
          "--example"
          "helper_read_probe"
          "--example"
          "dispatch_probe"
        ];
        postInstall = old.postInstall + ''
          for example in helper_read_probe dispatch_probe; do
            probe=$(find target -type f -path "*/release/examples/$example" | head -n1)
            install -Dm755 "$probe" $out/libexec/clamui/$example
          done
        '';
      });

      services.clamav.daemon.enable = true;
      services.clamav.updater.enable = true;
      # No network in the test VM: keep the ClamAV services from starting.
      systemd.services.clamav-daemon.wantedBy = lib.mkForce [ ];
      systemd.services.clamav-freshclam.wantedBy = lib.mkForce [ ];
      systemd.timers.clamav-freshclam.wantedBy = lib.mkForce [ ];

      users.users.alice = {
        isNormalUser = true;
        uid = 1000;
      };

      # Lets the test user pass the admin check without an agent, so the
      # test reaches the helper through pkexec and the shipped policy, and
      # the administrator probes through plain pkexec.
      security.polkit.extraConfig = ''
        polkit.addRule(function(action, subject) {
          if ((action.id == "io.github.linx_systems.clamui.apply-preferences"
               || action.id == "org.freedesktop.policykit.exec")
              && subject.user == "alice") {
            return polkit.Result.YES;
          }
        });
      '';
    };

  testScript =
    { nodes, ... }:
    let
      package = nodes.machine.programs.clamui.package;
      helper = "${package}/bin/clamui-apply-preferences";
      probe = "${package}/libexec/clamui/helper_read_probe";
      dispatchProbe = "${package}/libexec/clamui/dispatch_probe";
    in
    ''
      import json
      import shlex

      def dispatch(operation, arguments, timeout=300):
          command = shlex.join(["timeout", str(timeout), "${dispatchProbe}", operation, json.dumps(arguments)])
          output = machine.succeed("su - alice -c " + shlex.quote(command))
          return json.loads(output.strip().splitlines()[-1])

      machine.wait_for_unit("multi-user.target")

      with subtest("package and policy are installed"):
          machine.succeed("test -x /run/current-system/sw/bin/clamui")
          machine.succeed("test -f /run/current-system/sw/share/applications/io.github.linx_systems.ClamUI.desktop")
          policy = machine.succeed("cat /run/current-system/sw/share/polkit-1/actions/io.github.linx_systems.ClamUI.policy")
          assert "${helper}" in policy, "policy does not name the store helper"
          assert "/usr/bin/clamui-apply-preferences" not in policy

      with subtest("helper is a root-owned, read-only ELF binary"):
          machine.succeed("test \"$(stat -c %u:%a ${helper})\" = 0:555")
          machine.succeed("head -c4 ${helper} | grep -q ELF")

      with subtest("helper keeps its PKEXEC_UID and protocol checks"):
          status = machine.execute("${helper} --protocol=4 --read-config /etc/clamav/clamd.conf")[0]
          assert status == 3, f"expected exit 3 without PKEXEC_UID, got {status}"
          status = machine.execute("PKEXEC_UID=1000 ${helper} --protocol=3 --read-config /etc/clamav/clamd.conf")[0]
          assert status == 4, f"expected exit 4 for a foreign protocol, got {status}"

      with subtest("pkexec runs the store helper, which refuses NixOS-managed writes"):
          machine.succeed("install -d -o alice /tmp/stage && echo 'LogVerbose yes' > /tmp/stage/clamd.conf && chown alice /tmp/stage/clamd.conf")
          status, output = machine.execute(
              "su - alice -c '/run/wrappers/bin/pkexec ${helper} --protocol=4 /tmp/stage/clamd.conf /etc/clamav/clamd.conf' 2>&1"
          )
          assert "NixOS manages the ClamAV configuration" in output, output
          assert status == 1, f"expected exit 1, got {status}: {output}"
          machine.fail("grep -q '^LogVerbose yes' /etc/clamav/clamd.conf")

      with subtest("ClamUI trusts the store helper and reads through pkexec"):
          machine.succeed("install -m 0600 -o root -g root /dev/null /etc/clamav/clamui-probe.conf")
          machine.succeed("echo 'LogTime yes' > /etc/clamav/clamui-probe.conf")
          machine.fail("su - alice -c 'cat /etc/clamav/clamui-probe.conf'")
          output = machine.succeed("su - alice -c '${probe} /etc/clamav/clamui-probe.conf'")
          assert "LogTime yes" in output, output

      with subtest("the GUI reads the module's linked configuration itself"):
          # The module's files are world-readable links into the store. The
          # helper opens without following links and is not needed for them.
          machine.succeed("test -L /etc/clamav/clamd.conf")
          machine.fail("su - alice -c '${probe} /etc/clamav/clamd.conf'")
          loaded = dispatch("config.load", {"kind": "clamd", "path": "/etc/clamav/clamd.conf"})
          assert loaded["readable"] is True, loaded
          assert loaded["managed_by"] == "nixos", loaded

      with subtest("administrator probes find ss, timeout and stat in the system generation"):
          machine.fail("test -e /usr/bin/ss -o -e /usr/bin/stat -o -e /usr/bin/timeout")
          snapshot = dispatch("network.snapshot", {})
          assert snapshot["privileged_available"] is True, snapshot
          result = dispatch("network.snapshot_privileged", {})
          assert result["cancelled"] is False, result
          assert result["snapshot"]["privileged"] is True, result
          assert result["snapshot"]["sockets"], result

      with subtest("a forced update runs the system FreshClam as root"):
          # Without network FreshClam itself fails, after every trust check
          # has passed and the elevated script has started.
          result = dispatch("updater.update", {"force": True}, timeout=900)
          print(f"forced update: {json.dumps(result)[:3000]}")
          message = json.dumps(result)
          for refusal in ["trusted", "Cannot verify", "Cannot locate", "No trusted configuration", "Select the FreshClam"]:
              assert refusal not in message, message
          # pkexec logs the root command: the elevated script with the
          # system generation's FreshClam and the module's configuration.
          freshclam = machine.succeed("readlink -f /run/current-system/sw/bin/freshclam").strip()
          expected = [f"clamui-freshclam 1 {freshclam} ", "--trusted-configs /etc/clamav/freshclam.conf"]
          started = []
          for line in machine.succeed("journalctl -t pkexec -o json --all").splitlines():
              entry = json.loads(line).get("MESSAGE") or ""
              if isinstance(entry, list):
                  entry = bytes(entry).decode("utf-8", "replace")
              if "[USER=root]" in entry and all(part in entry for part in expected):
                  started.append(entry)
          assert started, f"no root FreshClam start for {freshclam}"

      with subtest("the CLI installer refuses on NixOS"):
          status, output = machine.execute("clamui install-privileged-helper 2>&1")
          assert status != 0, output
          assert "programs.clamui.enable" in output, output
    '';
}
