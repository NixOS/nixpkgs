{
  testers,
  package,
  ...
}:

# We want to test multiple things:
# - Initializing the database from an extract file
# - Running the dispatcher and executing a query
# - Querying the database using areas (since they are managed separately)
# - Updating the database
# For items 1 and 4, we need a http server overpass can download the planet file and updates from, so we spawn a second VM with NGINX to server it
testers.runNixOSTest {
  name = "test-overpass-api";
  nodes.overpass = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.jq
      package
    ];
    systemd.services.overpass-api = {
      environment = {
        OVERPASS_REPLICATE_ID = "auto";
        OVERPASS_UPDATE_FREQUENCY = "3600";
        OVERPASS_AREAS = "yes";
      };
      serviceConfig.ExecStart = ''
        ${package}/bin/overpass_run_osm3s \
                --db-dir=/var/lib/test_db/db \
                --diff-dir=/var/lib/test_db/diff \
                --diff-url=http://extract_server/updates \
                --meta=no
      '';
    };

  };
  nodes.extract_server = {
    networking.firewall.allowedTCPPorts = [ 80 ];
    services.nginx = {
      enable = true;
      virtualHosts."extract_server".locations."/".root = "/var/www/";
    };
  };
  testScript = ''
    start_all()
    # Copy the test data into the web server
    extract_server.succeed("""
    mkdir -p /var/www/
    cp ${./test-data/test.osm.pbf}  /var/www/test.osm.pbf
    cp ${./test-data/test.osm.pbf.md5} /var/www/test.osm.pbf.md5
    cp -r ${./test-data/updates} /var/www/updates/
    cp /var/www/updates/000/000/004.state.txt /var/www/updates/state.txt # Use an older state.txt file at the start, so we can test updates later
    """)
    # Make database directories, and copy in area generation rules
    overpass.succeed("""
    mkdir -p /var/lib/test_db/{diff/,db/rules/}
    cp ${./test-data/areas.osm3s} /var/lib/test_db/db/rules/areas.osm3s
    cp ${./test-data/areas_delta.osm3s} /var/lib/test_db/db/rules/areas_delta.osm3s
    """)
    extract_server.wait_for_unit("nginx.service")
    # Tries to initialize the database from an extract
    with subtest("test database initialization"):
        overpass.succeed("""
        ${package}/bin/overpass_import_osm_data \
        --db-dir=/var/lib/test_db/db \
        --diff-dir=/var/lib/test_db/diff \
        --diff-url=http://extract_server/updates \
        --data-source=http://extract_server/test.osm.pbf \
        --meta=no
        """)
    # Tests if the database can query data by starting the database and waiting until data is received
    with subtest("test to make sure the database can query data"):
        overpass.start_job("overpass-api.service")
        overpass.wait_for_unit("overpass-api.service")
        building_count = overpass.wait_until_succeeds("echo '[out:json];way[building];out;' | ${package}/bin/overpass_osm3s_query | jq '.elements | length'")
        assert building_count.strip() == "4", f"Expected building count is '4', got '{building_count.strip()}'. "
    # Tests if the database can perform area queries, since those are managed differently than normal queries
    with subtest("test to make sure the database can query data in an area"):
        # Wait until area queries don't fail
        overpass.wait_until_succeeds("echo '[out:json];area[name=Rosholt]->.rosholt;way[building](area.rosholt);out;' | ${package}/bin/overpass_osm3s_query | jq -er '.osm3s.timestamp_areas_base'")
        # Verify results of an area query
        rosholt_building_count = overpass.wait_until_succeeds("echo '[out:json];area[name=Rosholt]->.rosholt;way[building](area.rosholt);out;' | ${package}/bin/overpass_osm3s_query | jq '.elements | length'")
        assert rosholt_building_count.strip() == "4", f"Expected building count in Rosholt is '4', got '{rosholt_building_count.strip()}'. "
        overpass.stop_job("overpass-api.service")
    # Tests if the database is receiving updates by repeatedly checking the reported database timestamp
    with subtest("test to make sure the database can receive update"):
        # Now that we want to test receiving updates, we can set state.txt to be the most recent version
        extract_server.succeed("cp /var/www/updates/000/000/005.state.txt /var/www/updates/state.txt")
        overpass.start_job("overpass-api.service")
        overpass.wait_for_unit("overpass-api.service")
        # This timestamp number is from updates/000/000/005.state.txt
        # Since we don't know how long updates will take, just keep re-running it
        overpass.wait_until_succeeds("echo '[out:json];way[building];out;' | ${package}/bin/overpass_osm3s_query | jq -er '.osm3s.timestamp_osm_base==\"2026-12-02T13:00:00Z\"'")
  '';
}
