{
  lib,
  stdenv,
  rustPlatform,
  fetchCrate,
  fetchpatch2,
  aws-lc,
  cacert,
  gitMinimal,
  jq,
  nasm,
  pkg-config,
  sops,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "secretspec";
  version = "0.22.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-SoqZ53c31tHodUPxdZHlXirCElRBe2brrbjH4/aWkaE=";
  };

  cargoHash = "sha256-bUdk7mNGyjODIHNJn3fmxYZlNVU+O+/Xj7WtBQovhPI=";

  patches = [
    (fetchpatch2 {
      name = "fix-sigpipe-on-child-exit.patch";
      url = "https://github.com/cachix/secretspec/commit/a1da5201cc326d2b7238a43570f3351ed21b8822.patch?full_index=1";
      relative = "secretspec";
      hash = "sha256-bxg4czIewRCUm4OK7kwbjfnYehIY+1/GzmJQH4KjxAo=";
    })
  ];

  postPatch = ''
    patchShebangs tests/fixtures/bw-shim.sh
  '';

  # Windows builds AWS-LC from the crate's bundled source.
  nativeBuildInputs = if stdenv.hostPlatform.isWindows then [ nasm ] else [ pkg-config ];

  buildInputs = lib.optionals (!stdenv.hostPlatform.isWindows) [ aws-lc ];

  ${if stdenv.hostPlatform.isWindows then "preBuild" else null} = ''
    export AWS_LC_SYS_USE_SYSTEM=0
  '';

  nativeCheckInputs = [
    gitMinimal
    jq
    sops
  ];

  preCheck = ''
    export HOME="$TMPDIR"
    export NO_COLOR=1
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
    # File lease tests need the CLI on release builds.
    export SECRETSPEC_BIN="$PWD/$releaseDir/secretspec"
  '';

  # These tests mount RAM disks with hdiutil, which the Darwin sandbox prevents.
  ${if stdenv.hostPlatform.isDarwin then "checkFlags" else null} = [
    "--skip=secrets::output_redaction_tests::run_handoff_preserves_existing_owned_results"
    "--skip=installed_cli_hosts_a_lease_without_an_application_helper_hook"
    "--skip=published_lease_adapter_preserves_suffixes_and_io_errors"
    "--skip=installed_cli_works_with_closed_standard_descriptors"
    "--skip=validated_and_cloned_values_retain_the_lease"
    "--skip=native_release_revokes_hidden_dependencies_and_is_idempotent"
    "--skip=separate_results_share_storage_but_release_independently"
    "--skip=native_reader_requires_a_live_result_and_its_exact_path"
    "--skip=changing_storage_preserves_existing_results"
    "--skip=leased_typed_files_keep_their_extension"
  ];

  # A test binds to localhost, which requires an explicit Darwin sandbox exception.
  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Declarative secrets, every environment, any provider";
    homepage = "https://secretspec.dev";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      domenkozar
      sandydoo
    ];
    mainProgram = "secretspec";
  };
})
