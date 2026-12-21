{ lib, pkgs, ... }:
{
  name = "tangled-knot";
  meta.maintainers = with lib.maintainers; [ esteve ];

  nodes.machine = {
    services.tangled-knot = {
      enable = true;
      # Never use a world-readable store path for real secrets
      environmentFile = pkgs.writeText "knot.env" ''
        KNOT_MASTER_KEY=MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=
      '';
      settings = {
        server = {
          hostname = "knot.example.com";
          admins = [ "did:plc:abcdefghijklmnopqrstuvwx" ];
        };
        contact.email = "admin@knot.example.com";
        # Skip the boot-time handover from the default foster knot, which needs network access
        social.foster_url = "";
      };
    };
  };

  testScript = ''
    machine.wait_for_unit("tangled-knot.service")
    machine.wait_for_open_port(5555)
    machine.wait_for_open_port(2222)

    machine.succeed("curl --fail http://127.0.0.1:5555/")
    machine.succeed("curl --fail http://127.0.0.1:5555/xrpc/org.tangled.knot.describeKnot | grep admin@knot.example.com")
    machine.succeed("test -f /var/lib/knot/ssh_host_key")
    machine.succeed("test -f /var/lib/knot/sealed-keys")
  '';
}
