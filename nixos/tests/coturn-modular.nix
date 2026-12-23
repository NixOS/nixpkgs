{ pkgs, lib, ... }:
{
  _class = "nixosTest";
  name = "coturn-modular";

  nodes = {
    default =
      { pkgs, ... }:
      {
        system.services.coturn = {
          imports = [ pkgs.coturn.services.default ];
        };
      };

    secrets =
      { pkgs, config, ... }:
      let
        ip = config.networking.primaryIPAddress;
      in
      {
        boot.postBootCommands = ''
          echo "some-very-secret-string" > /run/coturn-secret
          ${pkgs.openssl}/bin/openssl req -x509 -newkey rsa:2048 -nodes \
            -keyout /run/coturn-key.pem -out /run/coturn-cert.pem \
            -days 1 -subj "/CN=${ip}" \
            -addext "subjectAltName=IP:${ip},IP:127.0.0.1"
          chmod 0600 /run/coturn-secret /run/coturn-key.pem
          chmod 0644 /run/coturn-cert.pem
        '';

        system.services.coturn-auth = {
          imports = [ pkgs.coturn.services.default ];
          coturn = {
            staticAuthSecretFile = "/run/coturn-secret";
            certFile = "/run/coturn-cert.pem";
            pkeyFile = "/run/coturn-key.pem";
            settings = {
              realm = "example.com";
              use-auth-secret = true;
              fingerprint = true;
            };
          };
        };

        system.services.coturn-lowport = {
          imports = [ pkgs.coturn.services.default ];
          coturn.settings = {
            listening-port = 443;
            tls-listening-port = 5443;
            listening-ip = [ "127.0.0.1" ];
            no-auth = true;
          };
        };
      };
  };

  testScript =
    { nodes, ... }:
    let
      uclient = lib.getExe' pkgs.coturn "turnutils_uclient";
      ip = nodes.secrets.networking.primaryIPAddress;
    in
    ''
      start_all()

      with subtest("by default works without configuration"):
          default.wait_for_unit("coturn.service")
          default.wait_for_open_port(3478)

      with subtest("works with staticAuthSecretFile, certFile, pkeyFile and multiple instances"):
          secrets.wait_for_unit("coturn-auth.service")
          secrets.wait_for_unit("coturn-lowport.service")
          secrets.wait_for_open_port(3478)
          secrets.wait_for_open_port(5349)
          secrets.wait_for_open_port(443, "127.0.0.1")

          # The /etc config ends with an empty secret key and never contains the secret
          secrets.succeed("tail -n 1 /etc/system-services/coturn-auth/turnserver.conf | grep -qx 'static-auth-secret='")
          secrets.fail("grep 'some-very-secret-string' /etc/system-services/coturn-auth/turnserver.conf")
          # The runtime config is private and has the secret appended to that line
          secrets.succeed("test $(stat -c %a /run/coturn-coturn-auth/turnserver.cfg) = 600")
          secrets.succeed("grep -qx 'static-auth-secret=some-very-secret-string' /run/coturn-coturn-auth/turnserver.cfg")

          # Loopback peers are forbidden by default
          out = secrets.fail("${uclient} -W some-very-secret-string 127.0.0.1 -DgX -e 127.0.0.1 -n 1 -c -y 2>&1")
          assert "error 403" in out, out
          # Allowed peer IP over UDP succeeds
          secrets.succeed("${uclient} -W some-very-secret-string ${ip} -DgX -e ${ip} -n 1 -c -y")
          # Allowed peer IP over TLS (using root-owned certFile/pkeyFile via LoadCredential) succeeds
          secrets.succeed("${uclient} -t -S -p 5349 -E /run/coturn-cert.pem -W some-very-secret-string ${ip} -DgX -e ${ip} -n 1 -c -y")

      with subtest("systemd hardening report"):
          default.log(default.execute("systemd-analyze security coturn.service | grep -v '✓'")[1])
    '';

  meta.maintainers = with lib.maintainers; [ moraxyc ];
}
