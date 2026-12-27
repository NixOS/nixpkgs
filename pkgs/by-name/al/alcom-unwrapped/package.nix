{
  aws-lc,
  cargo-about,
  cargo-tauri,
  fetchFromGitHub,
  fetchNpmDeps,
  glib-networking,
  lib,
  libsoup_3,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  npmHooks,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  webkitgtk_4_1,
  wrapGAppsHook4,
}:
let
  subdir = "vrc-get-gui";
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alcom";
  version = "1.1.10";
  src = fetchFromGitHub {
    owner = "vrc-get";
    repo = "vrc-get";
    tag = "gui-v${finalAttrs.version}";
    hash = "sha256-qC9kCIIdXq9KmwBQyxSBg7jJ+37Oy4x9n7nGkd2zKNQ=";
  };
  patches = [
    ./unity-fhsenv.patch
  ];

  __structuredAttrs = true;

  nativeBuildInputs = [
    cargo-about
    cargo-tauri.hook
    makeBinaryWrapper
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook4
  ];

  buildInputs = [
    aws-lc
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    libsoup_3
    webkitgtk_4_1
  ];

  cargoHash = "sha256-i8pdbdnovEUILiD2bG15UjlOngSxlMEMCx6W6J1ExP0=";
  buildFeatures = [ "no-self-updater" ];
  buildAndTestSubdir = subdir;

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm644 ${subdir}/icons/icon.png $out/share/icons/hicolor/512x512/apps/ALCOM.png
      for size in 32x32 64x64 128x128 128x128@2x; do
        install -Dm644 ${subdir}/icons/$size.png $out/share/icons/hicolor/''${size%x}/apps/ALCOM.png
      done
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeWrapper $out/Applications/ALCOM.app/Contents/MacOS/ALCOM $out/bin/ALCOM
    '';

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/${subdir}";
    hash = "sha256-flWM2ctaGak/KaTZ5sCj3Z28vIqOeiX8VJMTaIxg2fw=";
  };
  npmRoot = subdir;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^gui-v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Experimental GUI application to manage VRChat Unity Projects";
    homepage = "https://github.com/vrc-get/vrc-get";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      Scrumplex
      ImSapphire
    ];
    mainProgram = "ALCOM";
  };
})
