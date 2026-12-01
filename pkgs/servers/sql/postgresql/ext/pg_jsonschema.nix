{
  buildPgrxExtension,
  cargo-pgrx_0_16_1,
  fetchFromGitHub,
  lib,
  nix-update-script,
  postgresql,
  postgresqlTestExtension,
}:

buildPgrxExtension (finalAttrs: {
  inherit postgresql;
  cargo-pgrx = cargo-pgrx_0_16_1;

  pname = "pg_jsonschema";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "supabase";
    repo = "pg_jsonschema";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tM8XEHvnmN5KlwXOOdPJHUZBj5+tKJge7hxdqqgWlE8=";
  };

  cargoHash = "sha256-oZR91U5AAXDjGrn7CSdSyJAIX0Lwt3Xn0hSbJrjGDuQ=";

  # pgrx tests try to install the extension into postgresql nix store
  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };

    tests.extension = postgresqlTestExtension {
      inherit (finalAttrs) finalPackage;
      sql = ''
        CREATE EXTENSION pg_jsonschema;
      '';
      asserts = [
        {
          query = ''json_matches_schema('{"type": "object"}', '{"a": 1}')'';
          expected = "true";
          description = "json instance matching the schema is accepted";
        }
        {
          query = ''jsonb_matches_schema('{"type": "object", "required": ["a"]}', '{}')'';
          expected = "false";
          description = "jsonb instance missing a required property is rejected";
        }
        {
          query = ''jsonschema_is_valid('{"type": "not-a-type"}')'';
          expected = "false";
          description = "invalid schema is detected";
        }
      ];
    };
  };

  meta = {
    description = "JSON Schema validation functions for PostgreSQL";
    homepage = "https://github.com/supabase/pg_jsonschema";
    changelog = "https://github.com/supabase/pg_jsonschema/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ simon-andrews ];
    # PostgreSQL 19 is not yet supported; check after next package update.
    broken =
      lib.warnIf (finalAttrs.version != "0.3.4") "Is postgresql19Packages.pg_jsonschema still broken?"
        (lib.versionAtLeast postgresql.version "19");
  };
})
