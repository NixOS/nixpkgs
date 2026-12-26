# in Rewind VM test service Miniflux, with the client run from a container
{ pkgs, lib, ... }:
{
  name = "rewind-miniflux";
  meta.maintainers = with lib.maintainers; [ KiaraGrouwstra ];
  meta.hydraPlatforms = [ ];

  rewindvms.server = {
    services.miniflux = {
      enable = true;
      config.LISTEN_ADDR = "0.0.0.0:8080";
      adminCredentialsFile = pkgs.writeText "admin-credentials" ''
        ADMIN_USERNAME=admin
        ADMIN_PASSWORD=password
      '';
    };
    networking.firewall.allowedTCPPorts = [ 8080 ];
  };
  containers.client = { };

  testScript = ''
    api = "curl --fail --silent --show-error --user admin:password http://server:8080/v1"

    server.wait_for_unit("miniflux.service")
    client.wait_for_unit("multi-user.target")
    client.wait_until_succeeds(f"{api}/me | grep '\"is_admin\":true'", timeout=60)

    with subtest("data stays after a restart of the database and the service"):
        client.succeed(f"{api}/categories --json '{{\"title\": \"nixos\"}}'")
        server.succeed("systemctl restart postgresql.service miniflux.service")
        client.wait_until_succeeds(f"{api}/categories | grep '\"title\":\"nixos\"'", timeout=60)
  '';
}
