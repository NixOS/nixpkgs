{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.legejo;

  env = {
    LEGEJO_ADDR = lib.mkDefault "${cfg.ip}:${toString cfg.port}";
  }
  // lib.mapAttrs' (name: _: lib.nameValuePair "${name}_FILE" "%d/${name}") cfg.credentials
  // cfg.environment;
in
{
  meta.maintainers = [
    lib.maintainers.quantenzitrone
  ];

  options.services.legejo = {
    enable = lib.mkEnableOption "Legejo";
    package = lib.mkPackageOption pkgs "legejo" { };

    ip = lib.mkOption {
      type = lib.types.str;
      description = "ip legejo should listen on";
      default = "127.0.0.1";
      example = "0.0.0.0";
    };
    port = lib.mkOption {
      type = lib.types.port;
      description = "port legejo should listen on";
      default = 9853; # randomly selected
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      description = ''
        Environment variables to add to the Legejo systemd service.
        Used to configure legejo.

        For available configuration options see [the upstream docs](https://github.com/jularboolean/legejo/blob/main/docs/configuration.md#environment-variables)
        ([permalink](https://github.com/jularboolean/legejo/blob/464447718efa8f5abd058ca266c14cbd1f0d9b99/docs/configuration.md#environment-variables) if original link is broken).

        Note: Setting LEGEJO_ADDR will overwrite the `ip` and `port` option.
      '';
      default = { };
      example = {
        LEGEJO_PUBLIC_URL = "https://legejo.example.com";
      };
    };

    credentials = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      description = ''
        Takes the same keys as the `environment` option, but the values are
        paths on the target system containing the actual config value.

        The configured options are loaded with systemd `LoadCredential` and made
        aware to Legejo by appending `_FILE` to the environment variable name
        and pointing it to the resulting systemd `LoadCredential` path.
      '';
      default = { };
      example = {
        LEGEJO_ADMIN_PASSWORD = "/var/lib/secrets/legejo/admin-password";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (lib.intersectAttrs cfg.environment cfg.credentials) == { };
        message = "`services.legejo.environment` and `services.legejo.credentials` cannot contain same keys.";
      }
    ];

    systemd.services.legejo = {
      description = "Legejo Server";
      environment = env;
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package}";
      };
      confinement = {
        enable = true;
        mode = "chroot-only";
      };
    };
  };
}
