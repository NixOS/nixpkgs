{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.doubletake;
in
{
  options.programs.doubletake = {
    enable = lib.mkEnableOption "doubletake, an AirPlay sender for Linux";

    package = lib.mkPackageOption pkgs "doubletake" { };

    systemd = {
      enable = lib.mkEnableOption "systemd user service for doubletake" // {
        default = true;
      };

      target = lib.mkOption {
        type = lib.types.str;
        default = "default.target";
        description = ''
          The systemd target that will automatically start the doubletake service.

          By default, doubletake starts with the user session (`default.target`).
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    systemd.packages = lib.mkIf cfg.systemd.enable [ cfg.package ];

    systemd.user.services.doubletake.wantedBy = lib.mkIf cfg.systemd.enable [ cfg.systemd.target ];
  };

  meta.maintainers = with lib.maintainers; [ MuntasirSZN ];
}
