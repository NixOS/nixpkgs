{ pkgs, ... }:
let
  snakeoilCerts = import ./snakeoil-certs/snakeoil-certs.nix;
in
{
  name = "step-ca";
  nodes = {
    caserver =
      { config, pkgs, ... }:
      {
        environment.etc.password-file.source = snakeoilCerts.intermediate.password;
        services.step-ca = {
          enable = true;
          address = "[::]";
          port = 8443;
          openFirewall = true;
          intermediatePasswordFile = "/etc/${config.environment.etc.password-file.target}";
          settings = {
            dnsNames = [ "caserver" ];
            root = snakeoilCerts.root.cert;
            crt = snakeoilCerts.intermediate.cert;
            key = snakeoilCerts.intermediate.key;
            db = {
              type = "badger";
              dataSource = "/var/lib/step-ca/db";
            };
            authority = {
              provisioners = [
                {
                  type = "ACME";
                  name = "acme";
                }
              ];
            };
          };
        };
      };

    caclient =
      { config, pkgs, ... }:
      {
        security.acme.defaults.server = "https://caserver:8443/acme/acme/directory";
        security.acme.defaults.email = "root@example.org";
        security.acme.acceptTerms = true;

        security.pki.certificateFiles = [ snakeoilCerts.root.cert ];

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        services.nginx = {
          enable = true;
          virtualHosts = {
            "caclient" = {
              forceSSL = true;
              enableACME = true;
            };
          };
        };
      };

    caclientcaddy =
      { config, pkgs, ... }:
      {
        security.pki.certificateFiles = [ snakeoilCerts.root.cert ];

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        services.caddy = {
          enable = true;
          virtualHosts."caclientcaddy".extraConfig = ''
            respond "Welcome to Caddy!"

            tls caddy@example.org {
              ca https://caserver:8443/acme/acme/directory
            }
          '';
        };
      };

    catester =
      { config, pkgs, ... }:
      {
        security.pki.certificateFiles = [ snakeoilCerts.root.cert ];
      };
  };

  testScript = # python
    ''
      catester.start()
      caserver.wait_for_unit("step-ca.service")
      caserver.wait_until_succeeds("journalctl -o cat -u step-ca.service | grep '${pkgs.step-ca.version}'")

      caclient.wait_for_unit("acme-caclient.service")
      # The order is run asynchonously, keep trying.
      catester.wait_until_succeeds("curl https://caclient/ | grep \"Welcome to nginx!\"")

      caclientcaddy.wait_for_unit("caddy.service")
      # It’s hard to know when Caddy has finished the ACME dance with
      # step-ca, so we keep trying cURL until success.
      catester.wait_until_succeeds("curl https://caclientcaddy/ | grep \"Welcome to Caddy!\"")
    '';
}
