{ pkgs, ... }:

{
  name = "cage";
  meta = {
    maintainers = [ ];
  };

  nodes.machine =
    { ... }:

    {
      imports = [ ./common/user-account.nix ];

      fonts.packages = with pkgs; [ dejavu_fonts ];

      services.cage = {
        enable = true;
        user = "alice";
        program = pkgs.writeShellScript "cage-test-program" ''
          grep '^Cap' /proc/self/status > /tmp/cage-caps
          ${pkgs.bubblewrap}/bin/bwrap --ro-bind / / true > /tmp/cage-bwrap.log 2>&1
          echo $? > /tmp/cage-bwrap.rc
          exec ${pkgs.xterm}/bin/xterm
        '';
      };

      # Need to switch to a different GPU driver than the default one (-vga std) so that Cage can launch:
      virtualisation.qemu.options = [ "-vga none -device virtio-gpu-pci" ];
    };

  enableOCR = true;

  testScript =
    { nodes, ... }:
    let
      user = nodes.machine.users.users.alice;
    in
    ''
      with subtest("Wait for cage to boot up"):
          start_all()
          machine.wait_for_file("/run/user/${toString user.uid}/wayland-0.lock")
          machine.wait_until_succeeds("pgrep xterm")
          machine.wait_for_text("alice@machine")
          machine.screenshot("screen")

      with subtest("Verify no capabilities are leaked to cage or its children"):
          cage_pid = machine.succeed("systemctl show -p MainPID --value cage-tty1.service").strip()
          for status_cmd in (f"grep '^Cap' /proc/{cage_pid}/status", "cat /tmp/cage-caps"):
              caps = {
                  k: v.strip()
                  for line in machine.succeed(status_cmd).splitlines()
                  for k, v in [line.split(":", 1)]
              }
              for cap in ("CapInh", "CapPrm", "CapEff", "CapAmb"):
                  assert int(caps[cap], 16) == 0, f"Expected {cap} to be 0, got {caps[cap]}"

          bwrap_rc = int(machine.succeed("cat /tmp/cage-bwrap.rc").strip())
          bwrap_log = machine.succeed("cat /tmp/cage-bwrap.log")
          assert bwrap_rc == 0, f"bwrap failed (rc={bwrap_rc}): {bwrap_log}"
    '';
}
