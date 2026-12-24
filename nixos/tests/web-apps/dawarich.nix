{ ... }:
{
  name = "dawarich-nixos";

  nodes.machine =
    { lib, pkgs, ... }:
    {
      virtualisation.memorySize = 2048;

      services.dawarich = {
        enable = true;
        localDomain = "localhost";
        environment = {
          # Dawarich 1.22.0: test that we set ARCHIVE_ENCRYPTION_KEY correctly.
          ARCHIVE_RAW_DATA = "true";
        };
      };

      specialisation.tcp.configuration = {
        services.dawarich.webPort = 3000;
      };

      environment.etc.geojson.text =
        let
          # based on https://github.com/Freika/dawarich/raw/8c24764aa56a084e980e21bc2ffd13a72fd611db/spec/fixtures/files/geojson/export.json
          # but with different timestamps to avoid points being flagged as anomalies
          points = map (i: {
            lat = i / 10.0;
            lon = i / 10.0;
            timestamp = 1609459200 + i * 1000;
          }) (lib.range 1 10);

          mkGeoJsonPoint =
            {
              lat,
              lon,
              timestamp,
            }:
            {
              type = "Feature";
              geometry = {
                type = "Point";
                coordinates = [
                  lon
                  lat
                ];
              };
              properties = {
                altitude = 1;
                vertical_accuracy = 1;
                accuracy = 1;
                inherit timestamp;
              };
            };
        in
        builtins.toJSON {
          type = "FeatureCollection";
          features = map mkGeoJsonPoint points;
        };
    };

  testScript = /* py */ ''
    import json

    machine.wait_for_unit("dawarich.target")

    machine.wait_for_unit("dawarich-web.socket")
    machine.wait_for_unit("dawarich-web.service")
    machine.succeed("test -S /run/dawarich/web.sock")
    machine.fail("curl --fail http://127.0.0.1:3000/")
    machine.succeed("curl --fail http://localhost/")

    # Create admin user via ruby console (http endpoint requires CSRF token)
    machine.succeed("""
      dawarich-rails runner "User.create!(
        email: 'demo@dawarich.app',
        password: 'safepassword',
        password_confirmation: 'safepassword',
        admin: true,
        status: :active,
        active_until: 100.years.from_now)"
    """)

    # Get API key via ruby console
    api_key = machine.succeed("dawarich-rails runner \"puts User.find_by(email: 'demo@dawarich.app').api_key\"").strip().split("\n")[-1]

    res = machine.succeed(f"curl -f -H 'Authorization: Bearer {api_key}' http://localhost/api/v1/users/me")
    user_data = json.loads(res)
    assert user_data['user']['email'] == 'demo@dawarich.app'

    example_point = {
      "locations": [
        {
          "type": "Feature",
          "geometry": {
            "type": "Point",
            "coordinates": [
              -122.40530871,
              37.74430413
            ]
          },
          "properties": {
            "battery_state": "full",
            "battery_level": 0.7,
            "wifi": "dawarich_home",
            "timestamp": "2025-01-17T21:03:01Z",
            "horizontal_accuracy": 5,
            "vertical_accuracy": -1,
            "altitude": 0,
            "speed": 92.088,
            "speed_accuracy": 0,
            "course": 27.07,
            "course_accuracy": 0,
            "track_id": "799F32F5-89BB-45FB-A639-098B1B95B09F",
            "device_id": "8D5D4197-245B-4619-A88B-2049100ADE46"
          }
        }
      ]
    }
    machine.succeed(f"curl -f -H 'Authorization: Bearer {api_key}' --json '{json.dumps(example_point)}' http://localhost/api/v1/points")

    res = machine.succeed(f"curl -f -H 'Authorization: Bearer {api_key}' http://localhost/api/v1/points")
    assert len(json.loads(res)) == 1

    # Test watcher job import
    import_dir = "/var/lib/dawarich/imports/watched/demo@dawarich.app"
    machine.succeed(f"mkdir -p {import_dir} && cp /etc/geojson {import_dir}/example.json")

    machine.succeed('dawarich-rails runner "Import::WatcherJob.perform_now"')
    # job runs in the background so doesn't update immediately
    res = machine.wait_until_succeeds(f"curl -f -H 'Authorization: Bearer {api_key}' http://localhost/api/v1/points | grep '\"id\":2'")
    assert len(json.loads(res)) == 11

    # Check that ARCHIVE_ENCRYPTION_KEY is correctly set
    res = machine.succeed('dawarich-rails runner "Points::RawData::ArchiveJob.perform_now"')
    assert "Encryption::KeyNotConfigured" not in res

    with subtest("tcp"):
      machine.succeed("/run/current-system/specialisation/tcp/bin/switch-to-configuration test")
      machine.wait_for_open_port(3000)
      machine.succeed("test -S /run/dawarich/web.sock")
      machine.wait_until_succeeds(f"curl -f -H 'Authorization: Bearer {api_key}' http://127.0.0.1:3000/api/v1/users/me")
      # the first request may have to wait for the web service to boot
      res = machine.wait_until_succeeds(f"curl -f -H 'Authorization: Bearer {api_key}' http://localhost/api/v1/users/me")
      assert json.loads(res)['user']['email'] == 'demo@dawarich.app'
  '';
}
