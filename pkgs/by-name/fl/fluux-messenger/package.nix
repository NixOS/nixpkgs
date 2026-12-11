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
  version = "0.19.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    name = "${finalAttrs.pname}-${finalAttrs.version}-source";
    owner = "processone";
    repo = "fluux-messenger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FcyOi22qcU+AKw4vxJdrViJyNGvP3hMzEu72VmQdJsU=";
  };

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-fYbsrAj+LJuMtmRXwdIS4iVq8AaEYlsaOtjxAAmba+I=";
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

  cargoHash = "sha256-iO0hqemknilF2z0dlnYu4QDOfPzFN9t/9QmCeMyIzWQ=";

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

  nativeCheckInputs = [ cacert ];

  # libayatana-appindicator is not in the RUNPATH by default
  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [ libayatana-appindicator ];

  tauriBuildFlags = [ "--no-sign" ];

  # setting buildAndTestSubdir from the beginning interferes with buildPhase
  preCheck = "export buildAndTestSubdir=${finalAttrs.cargoRoot}";
  # tauriInstallHook only works when we are in cargoRoot
  preInstall = "pushd $buildAndTestSubdir";
<<<<<<< HEAD
<<<<<<< HEAD
  postInstall = "popd";
=======
<<<<<<< HEAD
<<<<<<< HEAD
  postInstall = "popd";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  postInstall = ''
    popd
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 packaging/flatpak/net.processone.fluux.metainfo.xml -t $out/share/metainfo
  '';
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  postInstall = "popd";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
