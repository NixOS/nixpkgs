{ lib, ... }:
{
  name = "display-manager-wayland-sessions";
  meta.maintainers = with lib.maintainers; [ ilkecan ];

  nodes.machine =
    { pkgs, ... }:
    {
      imports = [ ./common/user-account.nix ];

      services.displayManager = {
        sddm = {
          enable = true;
          wayland.enable = true;
        };
        autoLogin = {
          enable = true;
          user = "alice";
        };
        defaultSession = "custom";
        waylandSessions.custom = {
          Exec = "custom-session";
          DesktopNames = [
            "Custom"
            "Fallback"
          ];
          X-SDDM-Env = "CUSTOM_VARIABLE=value";
        };
      };

      environment.systemPackages = [
        (pkgs.writeShellScriptBin "custom-session" ''
          echo "$XDG_SESSION_TYPE $XDG_CURRENT_DESKTOP $CUSTOM_VARIABLE" > /tmp/session
          exec sleep infinity
        '')
      ];
    };

  testScript = ''
    machine.wait_until_succeeds("grep -Fx 'wayland Custom:Fallback value' /tmp/session")
  '';
}
