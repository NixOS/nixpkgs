{ lib, pkgs, ... }:
let
  sway = pkgs.sway.override { dbusSupport = false; };
  runtimeDir = "nixos-test-wayland";
  session = {
    XDG_RUNTIME_DIR = "/run/${runtimeDir}";
    SWAYSOCK = "/run/${runtimeDir}/sway-ipc.sock";
  };
  swayConfig = pkgs.writeText "test-sway.conf" ''
    xwayland disable
    output HEADLESS-1 mode 1024x768

    # Keep an idle keyboard on the seat between driver commands. Otherwise
    # clients can miss the first key press while binding a new wl_keyboard.
    # wtype keeps its keyboard until stdin reaches EOF.
    exec ${lib.getExe' pkgs.coreutils "sleep"} infinity | ${lib.getExe pkgs.wtype} -
  '';
in
{
  test-support.displayBackend = "wayland";

  environment.systemPackages = [ sway ];
  environment.variables = session // {
    WAYLAND_DISPLAY = "wayland-1";
  };

  fonts.enableDefaultPackages = true;

  systemd.services.test-wayland = {
    wantedBy = [ "multi-user.target" ];
    # Sway runs exec commands through sh.
    path = [ pkgs.bash ];
    environment = session // {
      WLR_BACKENDS = "headless";
      WLR_RENDERER = "pixman";
    };
    serviceConfig = {
      ExecStart = "${lib.getExe sway} --config ${swayConfig}";
      RuntimeDirectory = runtimeDir;
      RuntimeDirectoryMode = "0700";
      Restart = "on-failure";
    };
  };
}
