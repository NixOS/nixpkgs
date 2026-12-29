{ pkgs, ... }:
{
  name = "victorialogs-local-write";
  meta = {
    inherit (pkgs.victorialogs.meta) maintainers;
  };

  containers.machine =
    { pkgs, ... }:
    {
      services.victorialogs.enable = true;

      services.alloy.enable = true;
      environment.etc."alloy/config.alloy".text = /* hcl */ ''
        loki.source.journal "default" {
          forward_to = [loki.write.endpoint.receiver]
        }

        loki.write "endpoint" {
          endpoint {
            url = "http://localhost:9428/insert/loki/api/v1/push"
          }
        }
      '';

      environment.systemPackages = [ pkgs.curl ];
    };

  testScript = ''
    machine.wait_for_unit("victorialogs.service")
    machine.wait_for_unit("alloy.service")

    machine.succeed("echo 'meow' | systemd-cat -p info")
    machine.wait_until_succeeds("curl --fail http://localhost:9428/select/logsql/query -d 'query=\"meow\"' | grep meow")
  '';
}
