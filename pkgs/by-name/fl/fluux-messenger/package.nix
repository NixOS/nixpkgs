{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cargo-tauri,
  nodejs,
  npmHooks,
  fetchNpmDeps,
  pkg-config,
  aws-lc,
  webkitgtk_4_1,
  libayatana-appindicator,
  libxscrnsaver,
  cacert,
  wrapGAppsHook3,
  autoPatchelfHook,
  nix-update-script,
  swift,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fluux-messenger";
  version = "0.19.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    name = "${finalAttrs.pname}-${finalAttrs.version}-source";
    owner = "processone";
    repo = "fluux-messenger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zGAIeGSgk+5mAN7vFx3SQoFF/6/OGBRZ7SMpnUSSc3s=";
  };

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-AhrmOrP83ml978aIvqjPj8GWVj68Pvj+3gubk/WD/Y4=";
  };

  cargoRoot = "apps/fluux/src-tauri";

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace ${finalAttrs.cargoRoot}/tauri.macos.conf.json \
      --replace-fail 'node scripts/tauri-macos-share.mjs' 'node apps/fluux/scripts/tauri-macos-share.mjs' \
      --replace-fail 'node scripts/tauri-macos-widgets.mjs' 'node apps/fluux/scripts/tauri-macos-widgets.mjs'
    substituteInPlace apps/fluux/scripts/tauri-macos-share.mjs \
      --replace-fail "run('/usr/bin/xcrun', ['swiftc'," "run('swiftc', [" \
      --replace-fail "run('/usr/bin/xcrun', ['lipo'," "run('lipo', ["
  '';

  cargoHash = "sha256-w4VY8Bt9Ln3a3+v5ALWE/34KxsTEGujijlyKRfs9gcc=";

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ swift ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook3
    autoPatchelfHook
  ];

  buildInputs = [
    aws-lc
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    webkitgtk_4_1
    libayatana-appindicator
    libxscrnsaver
  ];

  # libayatana-appindicator is not in the RUNPATH by default
  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [ libayatana-appindicator ];

  tauriBuildFlags = [ "--no-sign" ];

  nativeCheckInputs = [ cacert ];

  # setting buildAndTestSubdir from the beginning interferes with buildPhase
  preCheck = "export buildAndTestSubdir=${finalAttrs.cargoRoot}";

  checkFlags = [
    # developer only use tests that invoke git
    "--skip=refreshes_the_commit"
  ];

  # tauriInstallHook only works when we are in cargoRoot
  preInstall = "pushd $buildAndTestSubdir";
  postInstall = ''
    popd
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 packaging/flatpak/net.process_one.fluux.metainfo.xml -t $out/share/metainfo
  '';

  # Stripping the Share Extension executable invalidates its bundle signature.
  stripExclude = lib.optionals stdenv.hostPlatform.isDarwin [ "FluuxShare" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "XMPP client for communities and organizations";
    longDescription = "A modern, Web and Desktop cross-platform XMPP client for communities and organizations, built with a reusable Typescript SDK and Tauri for desktop";
    changelog = "https://github.com/processone/fluux-messenger/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    homepage = "https://github.com/processone/fluux-messenger";
    license = lib.licenses.agpl3Plus;
    mainProgram = "fluux";
    maintainers = [ lib.maintainers.haansn08 ];
    platforms = lib.platforms.all;
    # see also https://github.com/processone/fluux-messenger/blob/main/fluux-messenger.doap
  };
})
