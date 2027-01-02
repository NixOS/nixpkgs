{
  lib,
  stdenv,
  alsa-lib,
  cargo-tauri,
  cmake,
  fetchFromGitHub,
  fetchNpmDeps,
  glib-networking,
  libayatana-appindicator,
  ninja,
  nix-update-script,
  nodejs,
  npmHooks,
  openssl,
  pkg-config,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook4,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "voicedeck";
  version = "0.2.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "GooDAnDReaDY";
    repo = "VoiceDeck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wlx8Ujkr1VJQKbFG6Xl/SPBSiCW1iRHUA4lffZXc/To=";
  };

  # Upstream startup fix (a566d81, first release 0.2.8): a fresh profile has
  # no history.jsonl and get_history_stats returned {}, leaving Studio blank.
  patches = [ ./fix-empty-stats.patch ];

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoHash = "sha256-sFXpt6UTodnGDr2iuATpyFaNxctXE6Q1jIy+9pp8Rg4=";

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-ZuYKrHL5PPZyHadEfSBDc+jnzk23p+72QP+jdhuR54s=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    ninja
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    glib-networking
    libayatana-appindicator
    openssl
    webkitgtk_4_1
  ];

  # libappindicator-sys dlopens the library by its bare soname, which is not
  # in the Nix profile; point it at the store path.
  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  buildFeatures = [ "custom-protocol" ];

  # Keep the bundled C/C++ speech engine portable across builders and CPUs.
  env = {
    CMAKE_ARGS = lib.concatStringsSep " " [
      "-DGGML_NATIVE=OFF"
      "-DGGML_AVX2=OFF"
      "-DGGML_FMA=OFF"
      "-DGGML_BMI2=OFF"
      "-DGGML_AVX512=OFF"
    ];
    CMAKE_GENERATOR = "Ninja";
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Local-first voice-to-text for Windows and Linux";
    homepage = "https://voicedeck.dev";
    changelog = "https://github.com/GooDAnDReaDY/VoiceDeck/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.GooDAnDReaDY ];
    platforms = lib.platforms.linux;
    mainProgram = "voicedeck";
  };
})
