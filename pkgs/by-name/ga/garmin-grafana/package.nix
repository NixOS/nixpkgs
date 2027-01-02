{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonPackage rec {
  pname = "garmin-grafana";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "arpanghosh8453";
    repo = "garmin-grafana";
    tag = "v${version}";
    hash = "sha256-AKm40ruVSlRibxzGkIEvz2FQAQ8ealw4A85TJZgXJz0=";
  };

  build-system = with python3Packages; [ setuptools ];

  nativeBuildInputs = with python3Packages; [ pyprojectVersionPatchHook ];

  dependencies = with python3Packages; [
    fitparse
    garminconnect
    influxdb
    influxdb3-python
    psycopg
    python-dotenv
  ];

  doCheck = false; # there are no tests

  dontCheckRuntimeDeps = true;

  postInstall = ''
    install -Dt $out/share/grafana-dashboards -m644 Grafana_Dashboard/Garmin-Grafana-Dashboard.json

    mkdir -p "$out/bin"
    rm -f "$out/bin/garmin-fetch"
    cat > "$out/bin/garmin-fetch" << 'EOF'
    #!/usr/bin/env python3
    import runpy

    if __name__ == "__main__":
        runpy.run_module("garmin_grafana.garmin_fetch", run_name="__main__", alter_sys=True)
    EOF
    chmod +x "$out/bin/garmin-fetch"
  '';

  passthru.grafana-dashboard = "${placeholder "out"}/share/grafana-dashboards/Garmin-Grafana-Dashboard.json";

  meta = {
    description = "Export Garmin data to InfluxDB";
    longDescription = ''
      A Python script to fetch Garmin health data and populate that in an InfluxDB database,
      for visualizing long-term health trends with Grafana
    '';
    homepage = "https://github.com/arpanghosh8453/garmin-grafana";
    changelog = "https://github.com/arpanghosh8453/garmin-grafana/releases/tag/v${version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ aciceri ];
    mainProgram = "garmin-fetch";
    platforms = lib.platforms.linux;
  };
}
