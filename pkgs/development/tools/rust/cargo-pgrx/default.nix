{
  fetchCrate,
  gitMinimal,
  lib,
  openssl,
  zstd,
  pkg-config,
  rustPlatform,
}:

let
  generic =
    {
      version,
      hash,
      cargoHash,
    }:
    rustPlatform.buildRustPackage {
      pname = "cargo-pgrx";

      inherit version;

      __structuredAttrs = true;

      src = fetchCrate {
        inherit version hash;
        pname = "cargo-pgrx";
      };

      inherit cargoHash;

      nativeBuildInputs = [
        pkg-config
      ];

      buildInputs = [
        openssl
        zstd
      ];

      nativeCheckInputs = lib.optionals (lib.versionAtLeast version "0.20") [
        gitMinimal
      ];

      preCheck = ''
        export PGRX_HOME=$(mktemp -d)
      '';

      checkFlags = [
        # requires pgrx to be properly initialized with cargo pgrx init
        "--skip=object_utils::tests::parses_managed_postmasters"
        # test name in versions < 0.18
        "--skip=command::schema::tests::test_parse_managed_postmasters"
        # requires tests/fixtures/workspace, which is not in the crate
        "--skip=command::upgrade::tests::find_package_manifest_in_workspace"
        "--skip=command::upgrade::tests::process_workspace_manifest"
        "--skip=command::upgrade::tests::process_workspace_package_manifest"
      ]
      ++ lib.optionals (lib.versionAtLeast version "0.20") [
        # requires tools/pgrx-collect-partial-bundle.sh, which is not in the crate
        "--skip=a_collected_partial_bundle_supplies_headers_to_the_build"
        "--skip=read_only_headers_are_collected"
      ];

      meta = {
        description = "Build Postgres Extensions with Rust";
        homepage = "https://github.com/pgcentralfoundation/pgrx";
        changelog = "https://github.com/pgcentralfoundation/pgrx/releases/tag/v${version}";
        license = lib.licenses.mit;
        maintainers = with lib.maintainers; [
          happysalada
          matthiasbeyer
          anish
        ];
        mainProgram = "cargo-pgrx";
      };
    };
in
{
  # Default version for direct usage.
  # Not to be used with buildPgrxExtension, where it should be pinned.
  # When you make an extension use the latest version, *copy* this to a separate pinned attribute.
  cargo-pgrx = generic {
    version = "0.20.1";
    hash = "sha256-VH1tfvWr54Bp4VGsyjuEdfE1TW0tgvhCCQiDTH2dQ2A=";
    cargoHash = "sha256-SVOezOIQwhr9otRQ6vFZaMw0Dywjc8XccmUrIjXj6/I=";
  };
}
// lib.mapAttrs (_: generic) (import ./pinned.nix)
