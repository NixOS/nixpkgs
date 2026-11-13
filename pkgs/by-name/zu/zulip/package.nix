{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchPnpmDeps,
  fetchzip,
  nodejs,
  pnpm_12,
  pnpmConfigHook,
  python3,
  electron_45,
  cacert,
  makeDesktopItem,
  makeBinaryWrapper,
  copyDesktopItems,
}:

let
  electron = electron_45;
  pnpm = pnpm_12;

  iconsToolset = fetchzip {
    url = "https://github.com/electron-userland/electron-builder-binaries/releases/download/icons@1.2.3/icons-bundle.tar.gz";
    hash = "sha256-onqiTAO2NU+obW43RdqUOyR45PqqRFelOborKng0TCs=";
  };
  iconsToolsetDir = "icons-toolset";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zulip";
  version = "5.14.2";

  src = fetchFromGitHub {
    owner = "zulip";
    repo = "zulip-desktop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RyYRwD3bx+ZnVhFscf5fK8D0K8TQ+QnbtiZ8CUZiH50=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-7U26LEHueQzNURp8sQuHwzc7zHD0mNXMCxPTeMf0s4Y=";
  };

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    cacert
  ];

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
    makeBinaryWrapper
    copyDesktopItems
    python3
  ];

  buildPhase = ''
    runHook preBuild

    cp -r ${electron.dist} electron-dist
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      # on darwin, `electron-dist` and `iconsToolsetDir` needs to be read/writable else encounter `EACCES: permission denied, open ...`
      chmod -R u+w electron-dist

      cp -r ${iconsToolset} ${iconsToolsetDir}
      chmod -R u+rw ${iconsToolsetDir}
      echo '{"type":"commonjs"}' >> ${iconsToolsetDir}/package.json
    ''}

    pnpm exec electron-vite build
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''ELECTRON_BUILDER_ICONS_TOOLSET_DIR=$(readlink --canonicalize ${iconsToolsetDir}) \''}
    npm_package_config_node_gyp_nodedir=${electron.headers} \
      pnpm exec electron-builder --dir \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron.version} \
      ${lib.optionalString stdenv.hostPlatform.isDarwin "-c.mac.identity=null"}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/lib/zulip"
    install -m 444 -D app/resources/zulip.png $out/share/icons/hicolor/512x512/apps/zulip.png
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    cp -r dist/*-unpacked/resources/app.asar* "$out/share/lib/zulip/"
    makeBinaryWrapper '${lib.getExe electron}' "$out/bin/zulip" \
      --add-flags "$out/share/lib/zulip/app.asar" \
      --inherit-argv0
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r dist/mac*/Zulip.app $out/Applications
    makeBinaryWrapper "$out/Applications/Zulip.app/Contents/MacOS/Zulip" "$out/bin/zulip"
  ''
  + ''
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "org.zulip.Zulip";
      exec = "zulip %U";
      icon = "zulip";
      desktopName = "Zulip";
      comment = "Zulip Desktop Client for Linux";
      categories = [
        "Chat"
        "Network"
        "InstantMessaging"
      ];
      startupWMClass = "org.zulip.Zulip";
      terminal = false;
    })
  ];

  meta = {
    description = "Desktop client for Zulip Chat";
    homepage = "https://zulip.com";
    donationPage = "https://zulip.com/help/support-zulip-project";
    downloadPage = "https://github.com/zulip/zulip-desktop";
    changelog = "https://github.com/zulip/zulip-desktop/blob/v${finalAttrs.version}/changelog.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      andersk
      debtquity
    ];
    platforms = lib.platforms.unix;
    mainProgram = "zulip";
  };
})
