{
  buildPgrxExtension,
  cargo-pgrx_0_20_1,
  fetchFromGitHub,
  lib,
  nix-update-script,
  postgresql,
  postgresqlTestExtension,
}:
buildPgrxExtension (finalAttrs: {
  inherit postgresql;
  cargo-pgrx = cargo-pgrx_0_20_1;

  pname = "pg_jsonschema";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "supabase";
    repo = "pg_jsonschema";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tM8XEHvnmN5KlwXOOdPJHUZBj5+tKJge7hxdqqgWlE8=";
  };

  doCheck = false;

  cargoHash = "sha256-pFiS9Hl6JNaE2TGcKp5V52q+GQ7zDL5eVk/+8gOTXjY=";
  cargoPatches = [
    # TODO: PostgreSQL 19 support (https://github.com/supabase/pg_jsonschema/pull/111)
    ./pgrx-0.20.1.patch
  ];

  passthru.updateScript = nix-update-script { };

  passthru.tests.extension = postgresqlTestExtension {
    inherit (finalAttrs) finalPackage;
    sql = ''
      CREATE EXTENSION pg_jsonschema;
    '';
    asserts = [
      {
        query = "json_matches_schema('{\"type\": \"object\"}', '{}')";
        expected = "true";
        description = "json object matches object schema";
      }
    ];
  };

  meta = {
    description = "PostgreSQL extension providing JSON Schema validation";
    homepage = "https://github.com/supabase/pg_jsonschema";
    changelog = "https://github.com/supabase/pg_jsonschema/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ anish ];
    platforms = postgresql.meta.platforms;
  };
})
