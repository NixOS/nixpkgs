{ pkgs, ... }: {
  name = "nightscout";
  meta.maintainers = with pkgs.lib.maintainers; [ bddvlpr ];

  nodes.server = {
    services.mongodb.package = pkgs.mongodb-ce;
    services.nightscout = {
      enable = true;
      enableLocalDB = true;
      port = 1338;
      environment = {
        INSECURE_USE_HTTP = "true";
        API_SECRET = "aaaaaaaaaaaa";
      };
    };

    systemd.services.nightscout.after = [ "mongodb.service" ];
  };

  testScript = ''
    import json

    machine.wait_for_unit("nightscout.service")
    machine.wait_for_open_port(1338)

    result = json.loads(server.succeed("curl -fsS http://127.0.0.1:1338/api/v1/status.json"))
    assert result["status"] == "ok" and result["apiEnabled"]
  '';
}
