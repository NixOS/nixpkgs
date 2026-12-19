{ lib, pkgs, ... }:

let
  snakeoil = import ./common/acme/server/snakeoil-certs.nix;
  inherit (snakeoil) domain;
in

{
  name = "webdav";

  meta.maintainers = [ lib.maintainers.pbsds ];

  containers.machine = { config, ... }: {

    systemd.tmpfiles.settings."10-dataset" = {
      "/data".d = {
        mode = "0700";
        user = "webdav";
      };
      "/data/pub".d = {
        mode = "0700";
        user = "webdav";
      };
      "/data/pub/foo".f = {
        mode = "0600";
        user = "webdav";
        argument = "Hello World!";
      };
      "/data/priv".d = {
        mode = "0700";
        user = "webdav";
      };
      "/data/priv/bar".f = {
        mode = "0600";
        user = "webdav";
        argument = "Goodbye World!";
      };
    };

    services.webdav = {
      enable = true;
      settings = {
        address = "127.0.0.1";
        port = 8080;
        behind_proxy = true;

        debug = true;

        prefix = "/";
        directory = "/data/pub";
        permissions = "R";

        users = [
          {
            username = "user";
            password = "{bcrypt}$2a$10$0JuzJnKhs48X0QsTslxlgOZc5iWEU1q1HNDTlJKWNndRqEv57Vn8e"; # hunter1
          }
          {
            username = "admin";
            password = "{bcrypt}$2a$10$vvqwCLF5Yx2VCaBg.xzF.OovLJfhhQKDyQttbRfmteD14W9Q8Ugr2"; # hunter2
            directory = "/data";
            permissions = "CRUD";
          }
        ];
      };
    };

    services.nginx = {
      enable = true;
      # addSSL = true;
      recommendedProxySettings = true;

      virtualHosts."${domain}" = {
        forceSSL = true;
        sslCertificate = snakeoil.${domain}.cert;
        sslCertificateKey = snakeoil.${domain}.key;
        locations."/".proxyPass = "http://127.0.0.1:${toString config.services.webdav.settings.port}";

        # https://github.com/hacdias/webdav#nginx-configuration-example
        locations."/".extraConfig = ''
          # Ensure COPY and MOVE commands work by rewriting the Destination header to
          # contain only the path, e.g. /test.txt. Note that the captured group already
          # includes the leading slash: adding another one would produce a Destination
          # such as //test.txt, which is parsed as a host name and rejected.
          set $dest $http_destination;
          if ($http_destination ~ "^https?://[^/]+(?<path>/.*)$") {
            set $dest $path;
          }
          proxy_set_header Destination $dest;
        '';
      };
    };

    security.pki.certificateFiles = [ snakeoil.ca.cert ];
    networking.extraHosts = ''
      ${config.networking.primaryIPAddress} ${domain}
    '';

    environment.systemPackages = [ pkgs.curl ];
  };

  testScript = ''
    start_all()
    machine.wait_for_unit("webdav.service")
    machine.wait_for_unit("nginx.service")
    machine.wait_for_open_port(443)

    with subtest("Test auth negatives"):
      assert machine.succeed("curl --silent               https://${domain}/") == "Not authorized\n"
      assert machine.succeed("curl --silent --user lol:no https://${domain}/") == "Not authorized\n"

    with subtest("Test user"):
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/foo") == "Hello World!"
      machine.succeed(       "curl --silent --user user:hunter1 https://${domain}/foo -X DELETE")
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/foo") == "Hello World!"
      machine.succeed(       "curl --silent --user user:hunter1 https://${domain}/foo -X MOVE -H 'Destination: https://${domain}/foo2'")
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/foo") == "Hello World!"
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/foo2") == "Not Found"

      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/bar") == "Not Found"
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/priv/bar") == "Not Found"
      assert machine.succeed("curl --silent --user user:hunter1 https://${domain}/../priv/bar") == "Not Found"

    with subtest("Test admin"):
      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/foo") == "Not Found"

      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/pub/foo") == "Hello World!"
      machine.succeed(       "curl --silent --user admin:hunter2 https://${domain}/pub/foo -X DELETE")
      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/pub/foo") == "Not Found"

      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/priv/bar") == "Goodbye World!"
      machine.succeed(       "curl --silent --user admin:hunter2 https://${domain}/priv/bar -X MOVE -H 'Destination: https://${domain}/priv/baz'")
      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/priv/bar") == "Not Found"
      assert machine.succeed("curl --silent --user admin:hunter2 https://${domain}/priv/baz") == "Goodbye World!"
  '';
}
