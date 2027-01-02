{ pkgs, ... }:
let

  username = "vltest";
  password = "rUceu1W41U"; # random string
  passwordFile = pkgs.writeText "password-file" password;
in
{
  name = "victorialogs-remote-write-with-vlagent";
  meta = {
    inherit (pkgs.victorialogs.meta) maintainers;
  };

  containers.server =
    { pkgs, ... }:
    {
      networking.firewall.allowedTCPPorts = [ 9428 ];
      services.victorialogs = {
        enable = true;
        basicAuthUsername = username;
        basicAuthPasswordFile = toString passwordFile;
      };
    };

  containers.client =
    { pkgs, ... }:
    {
      services.vlagent = {
        enable = true;
        remoteWrite = {
          url = "http://server:9428/internal/insert";
          basicAuthUsername = username;
          basicAuthPasswordFile = toString passwordFile;
        };
      };

      services.alloy.enable = true;
      environment.etc."alloy/config.alloy".text = /* hcl */ ''
        loki.source.journal "default" {
          forward_to = [loki.write.endpoint.receiver]
        }

        loki.write "endpoint" {
          endpoint {
            url = "http://localhost:9429/insert/loki/api/v1/push"
          }
        }
      '';

      environment.systemPackages = [ pkgs.curl ];
    };

  testScript = ''
    server.wait_for_unit("victorialogs.service")
    server.wait_for_open_port(9428)

    client.wait_for_unit("vlagent.service")
    client.wait_for_open_port(9429)

    client.wait_for_unit("alloy.service")

    client.succeed("echo 'meow' | systemd-cat -p info")

    server.wait_until_succeeds("curl -u ${username}:${password} --fail http://localhost:9428/select/logsql/query -d 'query=\"meow\"' | grep meow")
  '';
}
