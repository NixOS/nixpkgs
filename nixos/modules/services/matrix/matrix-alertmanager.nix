{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.matrix-alertmanager;
  rooms = room: lib.concatMapStringsSep "|" (r: "${r}/${room.roomId}") room.receivers;
  concatenatedRooms = lib.concatMapStringsSep "|" rooms (
    lib.filter (r: r.receivers != [ ]) cfg.matrixRooms
  );
in
{
  meta.maintainers = [ lib.maintainers.erethon ];

  options.services.matrix-alertmanager = {
    enable = lib.mkEnableOption "matrix-alertmanager";
    package = lib.mkPackageOption pkgs "matrix-alertmanager" { };
    port = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "Port that matrix-alertmanager listens on.";
    };
    homeserverUrl = lib.mkOption {
      type = lib.types.str;
      description = "URL of the Matrix homeserver to use.";
      example = "https://matrix.example.com";
    };
    matrixUser = lib.mkOption {
      type = lib.types.str;
      description = "Matrix user to use for the bot.";
      example = "@alertmanageruser:example.com";
    };
    matrixRooms = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            receivers = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              description = "List of receivers for this room";
            };
            roomId = lib.mkOption {
              type = lib.types.str;
              description = "Matrix room ID";
              apply =
                x:
                assert lib.assertMsg (lib.hasPrefix "!" x) "Matrix room ID must start with a '!'. Got: ${x}";
                x;
            };
          };
        }
      );
      description = ''
        Combination of Alertmanager receiver(s) and rooms for the bot to join.
        Each Alertmanager receiver can be mapped to post to a matrix room.

        Note, you must use a room ID and not a room alias/name. Room IDs start
        with a "!".
      '';
      example = [
        {
          receivers = [
            "receiver1"
            "receiver2"
          ];
          roomId = "!roomid:example.com";
        }
        {
          receivers = [ "receiver3" ];
          roomId = "!differentroomid:example.com";
        }
      ];
    };
    mention = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Makes the bot mention @room when posting an alert";
    };
    alertLinks = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption {
              type = lib.types.strMatching "[^:|]+";
              description = "Text of the link. Must not contain `:` or `|`.";
            };
            url = lib.mkOption {
              type = lib.types.strMatching "[^|]+";
              description = "URL template of the link. Must not contain `|`.";
            };
          };
        }
      );
      default = [ ];
      description = ''
        Custom links to add to each alert, in the order given. If not set, a
        single "Alert link" pointing to the alert's generator URL is added.

        URL templates can contain the placeholders `{generatorURL}`,
        `{labels.<name>}` and `{annotations.<name>}`. A link whose URL is just
        `{annotations.<name>}` is skipped for alerts that don't have that annotation.
      '';
      example = [
        {
          name = "Grafana";
          url = "{annotations.grafana}";
        }
        {
          name = "Silence";
          url = "https://alertmanager.example.com/#/silences/new?filter={labels.alertname}";
        }
      ];
    };
    tokenFile = lib.mkOption {
      type = lib.types.externalPath;
      description = "File that contains a valid Matrix token for the Matrix user.";
    };
    secretFile = lib.mkOption {
      type = lib.types.externalPath;
      description = "File that contains a secret for the Alertmanager webhook.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          let
            all = lib.concatMap (r: r.receivers) cfg.matrixRooms;
          in
          lib.unique all == all;
        message = "services.matrix-alertmanager.matrixRooms: each receiver can only be mapped to a single room.";
      }
    ];
    systemd.services.matrix-alertmanager = {
      description = "A bot to receive Alertmanager webhook events and forward them to chosen rooms.";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        DynamicUser = true;
        Restart = "always";
        RestartSec = "10s";
        LoadCredential = [
          "token:${cfg.tokenFile}"
          "secret:${cfg.secretFile}"
        ];
      };

      environment = {
        APP_PORT = toString cfg.port;
        MATRIX_HOMESERVER_URL = cfg.homeserverUrl;
        MATRIX_ROOMS = concatenatedRooms;
        MATRIX_USER = cfg.matrixUser;
        MENTION_ROOM = if cfg.mention then "1" else "0";
        NODE_ENV = "production";
        ALERT_LINKS = lib.mkIf (cfg.alertLinks != [ ]) (
          lib.concatMapStringsSep "|" (
            link: "${link.name}:${lib.replaceStrings [ "%" ] [ "%%" ] link.url}"
          ) cfg.alertLinks
        );
      };

      script = ''
        # shellcheck disable=SC2155
        export APP_ALERTMANAGER_SECRET=$(cat "''${CREDENTIALS_DIRECTORY}/secret")
        # shellcheck disable=SC2155
        export MATRIX_TOKEN=$(cat "''${CREDENTIALS_DIRECTORY}/token")
        exec ${lib.getExe cfg.package}
      '';
    };
  };
}
