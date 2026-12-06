{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.rustdesk;

  # The root `--service` starts the user server through `run_as_user`, i.e.
  # by executing the real binary again instead of going through the package
  # wrapper, so the GStreamer plugin paths have to reach that process via the
  # PAM session environment. `GST_PLUGIN_PATH` is additive, so plugins that
  # other packages install keep loading.
  gstreamerPluginPath = lib.makeSearchPath "lib/gstreamer-1.0" [
    pkgs.pipewire
    pkgs.gst_all_1.gst-plugins-base
    pkgs.gst_all_1.gstreamer.out
  ];
in
{
  options.programs.rustdesk = {
    enable = lib.mkEnableOption "the RustDesk remote desktop host";

    package = lib.mkPackageOption pkgs "rustdesk-flutter" {
      example = "pkgs.rustdesk";
      extraDescription = ''
        `pkgs.rustdesk-flutter` is the Flutter client and the recommended one.
        `pkgs.rustdesk` is the older Sciter build.
      '';
    };

    uinput.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to enable uinput for remote keyboard and mouse input.

        The root service creates the virtual input devices, so this only loads
        the kernel module and creates the device node.
      '';
    };

    gstreamer.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to add the GStreamer plugin paths to the PAM session
        environment, which is required for screen capture.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.security.sudo.enable || config.security.sudo-rs.enable;
        message = "`programs.rustdesk` requires `security.sudo` or `security.sudo-rs` to be enabled";
      }
    ];

    environment.systemPackages = [ cfg.package ];

    hardware.uinput.enable = lib.mkIf cfg.uinput.enable true;

    environment.sessionVariables = lib.mkIf cfg.gstreamer.enable {
      GST_PLUGIN_PATH = lib.mkDefault gstreamerPluginPath;
    };

    systemd.services.rustdesk = {
      description = "RustDesk host service";

      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      # `--service` shells out to loginctl, ps, pkill, getent, awk and sudo.
      # `/run/wrappers` provides the setuid sudo binary.
      path = [
        "/run/wrappers"
      ]
      ++ (with pkgs; [
        bash
        config.systemd.package
        coreutils
        findutils
        gawk
        glibc.getent
        gnugrep
        procps
        which
        xauth
        xrandr
      ]);

      environment = {
        # Lower audio latency for remote sessions, matching the values the
        # upstream .deb service ships with.
        PULSE_LATENCY_MSEC = "60";
        PIPEWIRE_LATENCY = "1024/48000";
      };

      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} --service";
        Restart = "on-failure";
        RestartSec = 5;
        KillMode = "mixed";
        TimeoutStopSec = 30;
        User = "root";
        LimitNOFILE = 100000;

        # The service and the per-user IPC sockets live in /tmp/rustdesk-*.
        PrivateTmp = false;

        # Hardening is deliberately limited: the service has to spawn the user
        # server via sudo, reach that user's X/Wayland session and use the IPC
        # sockets in /tmp.
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ knightfemale ];
}
