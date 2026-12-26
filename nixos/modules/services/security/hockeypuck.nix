{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.hockeypuck;
  settingsFormat = pkgs.formats.toml { };
in
{
  meta.maintainers = lib.teams.ngi.members;

  options.services.hockeypuck = {
    enable = lib.mkEnableOption "Hockeypuck OpenPGP Key Server";

    package = lib.mkPackageOption pkgs "hockeypuck" { };

    port = lib.mkOption {
      default = 11371;
      type = lib.types.port;
      description = "HKP port to listen on.";
    };

    settings = lib.mkOption {
      type = settingsFormat.type;
      default = { };
      example = lib.literalExpression ''
        {
          hockeypuck = {
            loglevel = "INFO";
            logfile = "/var/log/hockeypuck/hockeypuck.log";
            indexTemplate = "''${config.services.hockeypuck.package.passthru.web}/share/templates/index.html.tmpl";
            vindexTemplate = "''${config.services.hockeypuck.package.passthru.web}/share/templates/index.html.tmpl";
            statsTemplate = "''${config.services.hockeypuck.package.passthru.web}/share/templates/stats.html.tmpl";
            webroot = "''${config.services.hockeypuck.package.passthru.web}/share/webroot";

            hkp.bind = ":''${toString config.services.hockeypuck.port}";

            openpgp.db = {
              driver = "postgres-jsonb";
              dsn = "database=hockeypuck host=/var/run/postgresql sslmode=disable";
            };
          };
        }
      '';
      description = ''
        Configuration file for hockeypuck, here you can override
        certain settings (`loglevel` and
        `openpgp.db.dsn`) by just setting those values.

        For other settings you need to use lib.mkForce to override them.

        This service doesn't provision or enable postgres on your
        system, it rather assumes that you enable postgres and create
        the database yourself.

        Example:
        ```
          services.postgresql = {
            enable = true;
            ensureDatabases = [ "hockeypuck" ];
            ensureUsers = [{
              name = "hockeypuck";
              ensureDBOwnership = true;
            }];
          };
        ```
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.hockeypuck.settings.hockeypuck = {
      loglevel = lib.mkDefault "INFO";
      logfile = "/var/log/hockeypuck/hockeypuck.log";
      indexTemplate = "${cfg.package.passthru.web}/share/templates/index.html.tmpl";
      vindexTemplate = "${cfg.package.passthru.web}/share/templates/index.html.tmpl";
      statsTemplate = "${cfg.package.passthru.web}/share/templates/stats.html.tmpl";
      webroot = "${cfg.package.passthru.web}/share/webroot";

      hkp.bind = ":${toString cfg.port}";

      openpgp.db = {
        driver = "postgres-jsonb";
        dsn = lib.mkDefault "database=hockeypuck host=/var/run/postgresql sslmode=disable";
      };
    };

    users.users.hockeypuck = {
      isSystemUser = true;
      group = "hockeypuck";
      description = "Hockeypuck user";
    };
    users.groups.hockeypuck = { };

    systemd.services.hockeypuck = {
      description = "Hockeypuck OpenPGP Key Server";
      after = [
        "network.target"
        "postgresql.target"
      ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        WorkingDirectory = "/var/lib/hockeypuck";
        User = "hockeypuck";
        ExecStart = "${lib.getExe cfg.package} -config ${settingsFormat.generate "config.toml" cfg.settings}";
        Restart = "always";
        RestartSec = "5s";
        LogsDirectory = "hockeypuck";
        LogsDirectoryMode = "0755";
        StateDirectory = "hockeypuck";
      };
    };
  };
}
