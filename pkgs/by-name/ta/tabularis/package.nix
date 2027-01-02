{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  cargo-tauri,
  nodejs,
  pnpm_10,
  pnpmConfigHook,
  wrapGAppsHook4,
  webkitgtk_4_1,
  pkg-config,
  openssl,
  sqlite,
  zstd,
  cacert,
  gitMinimal,
  python3,
  procps,
  nix-update-script,
}:
let
  pnpm = pnpm_10;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tabularis";
  version = "0.38.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TabularisDB";
    repo = "tabularis";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+znFZey1el3n+mCllDengWdFe7Gr4oP24jx+1kW1eQA=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-6Vr29GYFaNLTHyBCOB8EeIa2j0jjths6cQGwmPML4nU=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 3;
    hash = "sha256-GDQoE1tDVLoP3GzO0mmLvb6TvjKyIPUw4LwNduBPVys=";
  };

  postPatch = ''
    substituteInPlace src-tauri/tauri.conf.json \
      --replace-fail '"createUpdaterArtifacts": true' '"createUpdaterArtifacts": false'
    substituteInPlace src-tauri/src/application/linked_folder_git.rs \
      --replace-fail 'Command::new("git")' 'Command::new("${lib.getExe gitMinimal}")'
  '';

  nativeBuildInputs = [
    cargo-tauri.hook

    nodejs
    pnpmConfigHook
    pnpm

    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = [
    openssl
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    webkitgtk_4_1
  ];

  nativeCheckInputs = [
    cacert
    gitMinimal
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ procps ];

  # Fails in sandbox
  checkFlags = map (x: "--skip=${x}") [
    "plugins::compat::tests::json_suffix_url_takes_legacy_path"
    "plugins::driver::startup_tests::registering_an_unresponsive_plugin_does_not_wait_for_handshake"
    "ssm_tunnel::tests::extend_path_tests::an_empty_inherited_path_still_gains_the_well_known_directories"
    "ssm_tunnel::tests::extend_path_tests::appends_well_known_directories_after_the_inherited_ones"
    "theme_packages::tests::author_journeys::author_generated_archives_use_read_only_discovery_and_exact_tracked_registry_updates"
    "theme_packages::tests::transport::cancellation_during_redirected_download_has_no_commit_or_profile_write"
    "theme_packages::tests::transport::integrity_and_download_limits_leave_the_previous_installation_unchanged"
    "theme_packages::tests::transport::latest_and_explicit_updates_follow_one_tracked_redirect_and_preserve_preferences"
    "theme_packages::tests::transport_edges::latest_archive_version_drift_preserves_the_previous_package"
  ];

  env.OPENSSL_NO_VENDOR = 1;

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight, developer-focused database management tool, built with Tauri and React";
    homepage = "http://tabularis.dev";
    changelog = "https://github.com/TabularisDB/tabularis/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    inherit (cargo-tauri.hook.meta) platforms;
    maintainers = with lib.maintainers; [ nartsiss ];
    mainProgram = "tabularis";
  };
})
