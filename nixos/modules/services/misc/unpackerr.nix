{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe
    getExe'
    mapAttrs
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    mkRemovedOptionModule
    ;
  inherit (lib.generators) mkValueStringDefault;
  inherit (lib.types)
    attrsOf
    bool
    float
    int
    oneOf
    passwdEntry
    str
    submodule
    ;

  cfg = config.services.unpackerr;
in
{
  imports = [
    (mkRemovedOptionModule [ "services" "unpackerr" "settings" ] ''
      Set Unpackerr's `UN_*` environment variables in `services.unpackerr.environment` instead.
      Their names are listed at https://unpackerr.zip/docs/install/configuration.
    '')
  ];

  options = {
    services.unpackerr = {
      enable = mkEnableOption "Unpackerr";

      environment = mkOption {
        type = submodule {
          freeformType = attrsOf (oneOf [
            bool
            int
            float
            str
          ]);
          options = {
            UN_CONFIG_FILE = mkOption {
              default = "%S/%N/unpackerr.toml";
              description = "Path of Unpackerr's config file in `/var/lib/unpackerr`.";
              readOnly = true;
              type = str;
            };
          };
        };
        default = { };
        example = {
          UN_RADARR_main_API_KEY = "filepath:/run/secrets/radarr/api-key";
          UN_RADARR_main_URL = "http://127.0.0.1:7878";
          UN_SONARR_main_API_KEY = "filepath:%d/sonarr-api-key";
          UN_SONARR_main_PATHS_0 = "/downloads";
          UN_SONARR_main_URL = "http://127.0.0.1:8989";
        };
        description = ''
          Unpackerr [environment variables](https://unpackerr.zip/docs/install/configuration),
          which override the config file saved by its web UI.
          Values undergo systemd [specifier expansion](https://www.freedesktop.org/software/systemd/man/latest/systemd.unit.html#Specifiers),
          so write `%%` for a literal `%`.
        '';
      };

      user = mkOption {
        type = passwdEntry str;
        default = "unpackerr";
        description = "User account under which Unpackerr runs.";
      };

      group = mkOption {
        type = passwdEntry str;
        default = "unpackerr";
        description = "Group under which Unpackerr runs.";
      };

      package = mkPackageOption pkgs "unpackerr" { };
    };
  };

  config = mkIf cfg.enable {
    systemd = {
      services.unpackerr = {
        description = "Unpackerr Archive Extractor";
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        environment = mapAttrs (_: mkValueStringDefault { }) cfg.environment;
        serviceConfig = {
          Type = "exec";
          User = cfg.user;
          Group = cfg.group;
          ExecReload = "${getExe' pkgs.coreutils "kill"} -HUP $MAINPID";
          ExecStart = getExe cfg.package;
          StateDirectory = "%N";
          Restart = "always";
        };
      };
    };

    users = {
      groups = mkIf (cfg.group == "unpackerr") { unpackerr = { }; };
      users = mkIf (cfg.user == "unpackerr") {
        unpackerr = {
          inherit (cfg) group;
          isSystemUser = true;
        };
      };
    };
  };

  meta.maintainers = with lib.maintainers; [
    connor-grady
    Wekuz
  ];
}
