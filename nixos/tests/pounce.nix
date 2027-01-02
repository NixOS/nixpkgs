{ lib, ... }:
let
  certs = import ./common/acme/server/snakeoil-certs.nix;
  inherit (certs) domain;
  inherit (certs."${domain}") cert key;
in
{
  name = "pounce";

  meta = with lib.maintainers; {
    maintainers = [ Scrumplex ];
  };

  nodes = {
    irc = {
      networking.firewall.allowedTCPPorts = [ 6697 ];

      services.ergochat = {
        enable = true;
        settings.server.listeners.":6697".tls = {
          inherit cert key;
        };
      };
    };
    machine = { nodes, pkgs, ... }: {
      networking.hosts."${nodes.irc.networking.primaryIPAddress}" = [ domain ];
      security.pki.certificateFiles = [ certs.ca.cert ];

      services.pounce = {
        enable = true;
        instances.local = {
          openFirewall = true;
          environmentFiles = [
            (pkgs.writeText "pounce.env" ''
              NICKNAME=foo
            '')
          ];
          settings = {
            host = domain;
            nick = "$NICKNAME";
            local-cert = cert;
            local-priv = key;
          };
        };
      };
    };
  };

  testScript = ''
    irc.start()
    irc.wait_for_unit("ergochat.service")

    start_all()
    machine.wait_for_unit("pounce-local.service")
  '';
}
