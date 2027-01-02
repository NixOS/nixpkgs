{
  lib,
  stdenv,
  rustPlatform,
  fetchFromTangled,
  pkg-config,
  aws-lc,
  zstd,
  rust-jemalloc-sys,
  sqlite,
  cacert,
  gitMinimal,
  git-lfs,
  openssh,
  writableTmpDirAsHomeHook,
  nix-update-script,
  nixosTests,

  withKnotMigrate ? stdenv.hostPlatform.isLinux,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tangled-knot";
  version = "1.21.0";
  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:j5hmlfdrwkvtxm7cjmu7j2is";
    tag = "knot-v${finalAttrs.version}";
    hash = "sha256-vXSmG8NxzR319ODxcQdZdE3uF/jzzuLeBXd4VxZ+xF8=";
  };

  cargoHash = "sha256-xFh54Mep7DADCxCHafj0M359Xcx/shzag/gucHbyh8A=";

  cargoBuildFlags = [
    "--package"
    "knot-server"
  ]
  ++ lib.optionals withKnotMigrate [
    "--package"
    "knot-migrate"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
    rust-jemalloc-sys
  ]
  ++ lib.optionals withKnotMigrate [
    sqlite
  ];

  cargoTestFlags =
    finalAttrs.cargoBuildFlags ++ lib.optionals stdenv.hostPlatform.isLinux [ "--package=knot-*" ];

  nativeCheckInputs = [
    cacert
    gitMinimal
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    git-lfs
    openssh # ssh-keygen
  ];

  # The LFS conformance test requires scutiger's git-lfs-transfer, which is not packaged
  env.KNOT_LFS_CONFORMANCE = "skip";

  checkFlags = [
    # Timing-dependent: fails when the clients finish before the certificate is swapped twice
    "--skip=tcp::tls_tests::concurrent_handshakes_survive_cert_reload_under_load"
    # Run the Go interop suite with `go test`, which needs a Go toolchain and network access
    "--skip=a_knotfeed_consumer_reads_the_ref_records"
    "--skip=an_indigo_client_consumes_the_firehose"
    "--skip=an_indigo_client_never_sees_a_private_repo_on_the_firehose"
    "--skip=fostered_repos_announce_to_firehose"
    "--skip=indigo_client_reads_and_verifies_whole_knot"
    "--skip=indigo_client_reads_tickets_and_patches_in_the_org_tangled_shapes"
    "--skip=indigo_client_resolves_bobs_issue_and_matches_his_attestation_from_the_local_plc"
    "--skip=seeded_knot_fosters_foreign_repo_verbatim"
    "--skip=spindle_reads_the_private_tip_and_polls_from_it"
  ];

  # Tests start servers on localhost
  __darwinAllowLocalNetworking = true;

  passthru = {
    tests.nixos = nixosTests.tangled-knot;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^knot-v(\\d+\\.\\d+\\.\\d+)$"
      ];
    };
  };

  meta = {
    description = "Git server for Tangled, the code hosting platform based on ATProto";
    homepage = "https://tangled.org/tangled.org/core";
    changelog = "https://tangled.org/tangled.org/core/tags/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    mainProgram = "knot-server";
    platforms = lib.platforms.unix;
  };
})
