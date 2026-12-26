{ config, lib, ... }:
{
  name = "geoclue2";
  meta = {
    maintainers = with lib.maintainers; [ rhendric ];
  };

  nodes.static = {
    imports = [ common/user-account.nix ];

    location = {
      latitude = 12.345;
      longitude = -67.890;
    };

    services.geoclue2 = {
      enable = true;
      enableDemoAgent = true;
      enableStatic = true;
      staticAltitude = 123.45;
      staticAccuracy = 1000;
    };
  };

  nodes.ip = {
    imports = [ common/user-account.nix ];

    services.geoclue2 = {
      enable = true;
      enableDemoAgent = true;
      # The IP source sends its Ichnaea query to this URL too.
      geoProviderUrl = "http://localhost/v1/geolocate";
    };

    services.nginx = {
      enable = true;
      virtualHosts.localhost.locations."/v1/geolocate".return =
        "200 '{\"location\": {\"lat\": 12.345, \"lng\": -67.89}, \"accuracy\": 1000}'";
    };
  };

  testScript =
    let
      inherit (config.node) pkgs;
    in
    ''
      start_all()

      whereAmI = static.succeed('machinectl shell alice@.host ${pkgs.geoclue2}/libexec/geoclue-2.0/demos/where-am-i -t 5')
      assert ("Latitude:    12.345000°" in whereAmI), f"Incorrect latitude in:\n{whereAmI}"
      assert ("Longitude:   -67.890000°" in whereAmI), f"Incorrect longitude in:\n{whereAmI}"
      assert ("Altitude:    123.450000 meters" in whereAmI), f"Incorrect altitude in:\n{whereAmI}"
      assert ("Accuracy:    1000 meters" in whereAmI), f"Incorrect accuracy in:\n{whereAmI}"

      ip.wait_for_unit("nginx.service")
      whereAmI = ip.succeed('machinectl shell alice@.host ${pkgs.geoclue2}/libexec/geoclue-2.0/demos/where-am-i -t 15')
      assert ("Latitude:    12.345000°" in whereAmI), f"Incorrect latitude in:\n{whereAmI}"
      assert ("Longitude:   -67.890000°" in whereAmI), f"Incorrect longitude in:\n{whereAmI}"
    '';
}
