{
  fetchFromGitHub,
  lib,
  openssl,
  postgresql,
  postgresqlBuildExtension,
  postgresqlTestExtension,
}:

postgresqlBuildExtension (finalAttrs: {
  pname = "pg_local_cache";
  version = "3.1.0";

  src = fetchFromGitHub {
    owner = "profundium";
    repo = "pg_local_cache";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TZP9BtDUDMCQEUuttBu7PzgPL8rxc3hJQ+KfFwdM0yk=";
  };

  buildInputs = [ openssl ];

  passthru.tests.extension = postgresqlTestExtension {
    inherit (finalAttrs) finalPackage;
    postgresqlExtraSettings = ''
      shared_preload_libraries = 'pg_local_cache'
      pg_local_cache.database = 'test_db'
      pg_local_cache.port = 0
      pg_local_cache.memory_budget_mb = 64
    '';
    sql = ''
      CREATE ROLE local_cache_worker LOGIN NOINHERIT NOSUPERUSER
        NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
      CREATE EXTENSION pg_local_cache;
      GRANT CONNECT ON DATABASE test_db TO local_cache_worker;
      GRANT USAGE ON SCHEMA local_cache TO local_cache_worker;
      GRANT SELECT ON TABLE local_cache.mapping TO local_cache_worker;

      CREATE TABLE items (
        id bigint PRIMARY KEY,
        val text NOT NULL
      );
      INSERT INTO items VALUES (1, 'initial');

      SELECT local_cache.attach_table('public.items'::regclass, false, 'items');
      UPDATE items SET val = 'updated' WHERE id = 1;
      SELECT local_cache.reconcile_table('public.items'::regclass);
      SELECT local_cache.invalidate('items');
    '';
    asserts = [
      {
        query = "SELECT (local_cache.health() ->> 'ready')::boolean";
        expected = "true";
        description = "extension reports ready state";
      }
      {
        query = "SELECT count(*) FROM local_cache.mapping WHERE namespace = 'items'";
        expected = "1";
        description = "attached table is registered in local_cache.mapping";
      }
      {
        query = "SELECT (local_cache.stats() ->> 'invalidations')::bigint >= 1";
        expected = "true";
        description = "invalidation counter increments";
      }
      {
        query = "SELECT val FROM items WHERE id = 1";
        expected = "'updated'";
        description = "attached table updates succeed";
      }
    ];
  };

  meta = {
    description = "Transaction-aware PostgreSQL primary-key row cache served over RESP";
    homepage = "https://github.com/profundium/pg_local_cache";
    changelog = "https://github.com/profundium/pg_local_cache/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [ maxbronnikov10 ];
    platforms = postgresql.meta.platforms;
    license = lib.licenses.mit;
    broken =
      lib.warnIf (finalAttrs.version != "3.1.0") "Is postgresql19Packages.pg_local_cache still broken?"
        (lib.versionAtLeast postgresql.version "19");
  };
})
