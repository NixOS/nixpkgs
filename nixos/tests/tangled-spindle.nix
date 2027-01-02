{ lib, pkgs, ... }:
{
  name = "tangled-spindle";
  meta.maintainers = with lib.maintainers; [ esteve ];

  nodes.machine = {
    virtualisation.memorySize = 2048;

    services.tangled-spindle = {
      enable = true;
      # Never use a world-readable store path for a real key
      keyFile = pkgs.runCommand "spindle-key.pem" { nativeBuildInputs = [ pkgs.openssl ]; } ''
        openssl ecparam -name prime256v1 -genkey -noout -out $out
      '';
      settings = {
        SPINDLE_SERVER_HOSTNAME = "spindle.example.com";
        SPINDLE_SERVER_OWNER = "did:plc:abcdefghijklmnopqrstuvwx";
        SPINDLE_CONTACT_EMAIL = "admin@spindle.example.com";
      };
    };
  };

  testScript = ''
    machine.wait_for_unit("tangled-spindle.service")
    machine.wait_for_open_port(6555)

    machine.succeed("curl --fail http://127.0.0.1:6555/_health")
    machine.succeed("curl --fail http://127.0.0.1:6555/.well-known/did.json | grep did:web:spindle.example.com")
    machine.succeed("test -f /var/lib/spindle/spindle.db")
    machine.succeed("spindle allowlist add did:plc:zyxwvutsrqponmlkjihgfedc")
  '';
}
