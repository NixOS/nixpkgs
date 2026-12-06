{ pkgs, lib, ... }:
{
  name = "uwsm";
  meta.maintainers = with lib.maintainers; [ yiyu ];

  nodes.machine = {
    imports = [ ./common/user-account.nix ];
    services.getty.autologinUser = "alice";

    programs.sway.enable = true;
    programs.uwsm = {
      enable = true;
      waylandCompositors.sway = {
        prettyName = "Sway";
        binPath = "/run/current-system/sw/bin/sway";
      };
    };

    # The GLES2 renderer of wlroots does not work in the VM
    environment.variables.WLR_RENDERER = "pixman";

    programs.bash.loginShellInit = ''
      if [ "$(tty)" = /dev/tty1 ]; then
        exec uwsm start -- sway-uwsm.desktop
      fi
    '';
  };

  testScript = ''
    machine.wait_for_unit("user@1000.service")
    machine.wait_until_succeeds("systemctl --user --machine=alice@ is-active graphical-session.target")

    env = machine.succeed("systemctl --user --machine=alice@ show-environment")
    assert "WAYLAND_DISPLAY=" in env, "uwsm did not export the session environment"
    for guard in ["__ETC_PROFILE_DONE", "__NIXOS_SET_ENVIRONMENT_DONE"]:
        assert f"{guard}=" not in env, f"{guard} leaked into the user manager"

    # A login shell of a user service with a minimal PATH sets up the environment
    machine.succeed(
        "systemd-run --user --machine=alice@ --wait --collect --pipe"
        " --setenv=PATH=${lib.makeBinPath [ pkgs.coreutils ]}"
        " ${lib.getExe pkgs.bashInteractive} -lc 'command -v sway'"
    )
  '';
}
