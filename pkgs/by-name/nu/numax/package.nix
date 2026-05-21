{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitUpdater,
  pkg-config,
  aws-lc,
  openssl,
  stdenv,
  apple-sdk,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "numax";
  version = "0.1.7";

  src = fetchFromGitHub {
    owner = "GianIac";
    repo = "numax";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XgW/fYEfK9Pc37D2S1Yy/qgUQIxSQ29ynoK0MUTqxL4=";
  };

  cargoHash = "sha256-2g+Wu6ESE+AmTWzN2z4BVNoZogMjHF9hDXirGaSKdcw=";

  nativeBuildInputs = [ pkg-config ];

  __structuredAttrs = true;

  strictDeps = true;

  buildInputs = [
    aws-lc
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk
  ];

  env.AWS_LC_SYS_USE_SYSTEM = true;

  checkFlags =
    # Flaky/timing-dependent tests that fail in the sandbox
    map (test: "--skip=sync_manager::manager::tests::${test}") [
      "detector_soak::detector_convergence_smoke_json"
      "detector_soak::detector_smoke_json_and_bincode"
      "detector_soak::process::native_commands_report_failure_timeout_cap_and_reap"
      "detector_soak::process::remote_history_three_process_fixture"
      "rate::real_direct_probe_rtt_reduces_and_recovers_gossip_rate"
      "remote_push_is_forwarded_to_a_connected_neighbor"
    ];

  passthru = {
    updateScript = gitUpdater { rev-prefix = "v"; };
  };

  meta = {
    description = "A distributed CLI and sync runner utility";
    downloadPage = "https://github.com/GianIac/numax";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "nx";
    platforms = lib.platforms.linux ++ lib.platforms.windows ++ lib.platforms.darwin;
  };
})
