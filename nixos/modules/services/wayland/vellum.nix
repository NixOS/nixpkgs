{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.vellum;

  inherit (lib)
    getExe
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    ;

  toml = pkgs.formats.toml { };
  nvidia = config.hardware.nvidia.package;
in
{
  imports = [ (lib.mkRenamedOptionModule [ "programs" "vellum" ] [ "services" "vellum" ]) ];

  options.services.vellum = {
    enable = mkEnableOption "vellum, a live screen annotation overlay for Wayland";

    package = mkPackageOption pkgs "vellum" { };

    settings = mkOption {
      inherit (toml) type;
      default = { };
      description = ''
        Configuration written to {file}`/etc/xdg/vellum/config.toml`.
        See <https://github.com/greyxp1/vellum/wiki>.
      '';
      example = {
        default_tool = "arrow";
        remember_last_tool = false;
        default_fill_shapes = true;
        feedback_duration_ms = 250;
        tools.pen = {
          primitive = "pen";
          opacity = 0.75;
        };
        palette = [
          "#FF6B6B"
          "#FFD93D"
          "#6BCB77"
          "#4D96FF"
          "#845EC2"
        ];
      };
    };

    graphicsDriver = mkOption {
      type = lib.types.enum [
        "auto"
        "nvidia"
      ];
      default = "auto";
      description = ''
        Driver discovery for the Vellum service. Selecting NVIDIA avoids
        loading other Vulkan and EGL drivers, reducing memory use. It requires
        the NixOS NVIDIA driver and disables software rendering fallback for Vellum.
      '';
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion =
          cfg.graphicsDriver != "nvidia" || lib.elem "nvidia" config.services.xserver.videoDrivers;
        message = ''services.vellum.graphicsDriver = "nvidia" requires the NixOS NVIDIA driver.'';
      }
    ];

    environment = {
      systemPackages = [ cfg.package ];

      etc."xdg/vellum/config.toml" = mkIf (cfg.settings != { }) {
        source = toml.generate "vellum-config.toml" cfg.settings;
      };
    };

    systemd.user.services.vellum = {
      description = "Vellum screen annotation overlay";
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      restartTriggers = lib.optionals (cfg.settings != { }) [
        config.environment.etc."xdg/vellum/config.toml".source
      ];
      environment = mkIf (cfg.graphicsDriver == "nvidia") {
        VK_DRIVER_FILES = "${nvidia}/share/vulkan/icd.d/nvidia_icd.json";
        __EGL_VENDOR_LIBRARY_FILENAMES = "${nvidia}/share/glvnd/egl_vendor.d/10_nvidia.json";
      };
      serviceConfig = {
        ExecStart = getExe cfg.package;
        Type = "exec";
        Restart = "on-failure";
      };
    };
  };

  meta = {
    maintainers = with lib.maintainers; [
      greyxp1
      poz
    ];
  };
}
