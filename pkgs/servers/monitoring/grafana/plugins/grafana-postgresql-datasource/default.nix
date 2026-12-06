{ grafanaPlugin, lib }:

grafanaPlugin {
  pname = "grafana-postgresql-datasource";
  inherit (lib.importTOML ./sources.toml) version packages;
  meta = {
    description = "Data source for PostgreSQL and compatible databases";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ c0deaddict ];
  };
}
