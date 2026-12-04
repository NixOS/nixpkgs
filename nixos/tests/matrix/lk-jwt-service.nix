{
  pkgs,
  lib,
  ...
}:
{
  name = "lk-jwt-service";
  meta.maintainers = with lib.maintainers; [
    quadradical
    rntpts
  ];

  nodes.machine =
    let
      keyFileContent = builtins.toFile "lk-jwt-service-key" "f6lQGaHtM5HfgZjIcec3cOCRfiDqIine4CpZZnqdT5cE";

      # example as config from upstream documentation
      appserviceConfig = builtins.toFile "lk-jwt-service.json" (
        builtins.toJSON {
          id = "lk-jwt-service";
          as_token = "<random token 1>";
          hs_token = "<random token 2>";
          sender_localpart = "_lk_jwt_service";
          namespaces = {
            users = [
              {
                exclusive = false;
                regex = ".*";
              }
            ];
          };
          url = null;
          "io.element.msc4502.scopes" = [
            "urn:matrix:client:io.element.msc4502:rooms:is_joined"
          ];
          "io.element.msc4512.proxy_prefix" = "rtc/livekit";
          "io.element.msc4512.proxy_url" = "http://lk-jwt-service:8080";
        }
      );
    in
    { config, ... }: {
      systemd.services.setupConfigFiles = {
        requiredBy = [ "lk-jwt-service.service" ];
        before = [ "lk-jwt-service.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${lib.getExe' pkgs.coreutils "cp"} ${keyFileContent} /etc/credstore/lk-jwt-service.key";
          UMask = "0077"; # to test loading via credentials works
        };
      };

      services.lk-jwt-service = {
        enable = true;
        environment = {
          LIVEKIT_JWT_BIND = ":8000";
          LIVEKIT_HS_SERVER_NAME = "matrix.example.org";
          LIVEKIT_FULL_ACCESS_HOMESERVERS = "matrix.example.org";
          LIVEKIT_URL = "wss://127.0.0.1:8100";
          LIVEKIT_KEY = "lk-jwt-service";
        };
        credentials = {
          LIVEKIT_SECRET_FROM_FILE = "lk-jwt-service.key";
          LIVEKIT_AS_REGISTRATION_FILE = appserviceConfig;
        };
      };

      environment.systemPackages = [ config.services.lk-jwt-service.package ];
    };

  testScript = ''
    machine.wait_for_unit("lk-jwt-service.service")
    machine.wait_for_open_port(8000)
    machine.succeed('env LIVEKIT_JWT_BIND=:8000 healthcheck')
  '';
}
