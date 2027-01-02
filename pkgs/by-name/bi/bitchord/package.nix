{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  nodejs,
  electron_45,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
}:

stdenv.mkDerivation (finalAttrs: {
  strictDeps = true;
  __structuredAttrs = true;

  pname = "bitchord";
  version = "1.12";

  src = fetchFromGitHub {
    owner = "TeamBitChord";
    repo = "BitChord-PC";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gdh6U7gO/mHJ05C9WQ6Fn1swaFSr+WRfgfOPMRza0bY=";
  };

  patches = [ ./disable-updates.patch ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      patches
      ;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    hash = "sha256-0U7WsUVjBnSdfrWZ72YftnrWmkejjN3gfUR8hA9Gwz8=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm_12
    pnpmConfigHook
    makeWrapper
    copyDesktopItems
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    # placeholder: the build fails if unset
    VITE_PARTY_SERVER_URL = "https://party.example.com";
  };

  buildPhase = ''
    runHook preBuild
    pnpm --filter @bitchord/desktop build:app
    cp -r ${electron_45.dist} electron-dist
    chmod -R u+w electron-dist
    cd desktop
    pnpm exec electron-builder --dir \
      -c.electronDist=../electron-dist \
      -c.electronVersion=${electron_45.version}
    cd ..
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/bitchord
    cp -r desktop/release/linux-unpacked/resources $out/share/bitchord/
    install -Dm644 desktop/build/icon.png $out/share/pixmaps/bitchord.png
    makeWrapper ${lib.getExe electron_45} $out/bin/bitchord \
      --add-flags $out/share/bitchord/resources/app.asar \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --inherit-argv0
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "bitchord";
      desktopName = "BitChord";
      exec = "bitchord";
      icon = "bitchord";
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
      ];
    })
  ];

  meta = {
    description = "YouTube Music client";
    longDescription = ''
      Built from source without upstream's private server URLs, so Listen
      Together and addons requiring BitChord authentication do not work.
    '';
    homepage = "https://github.com/TeamBitChord/BitChord-PC";
    license = lib.licenses.gpl3Only;
    mainProgram = "bitchord";
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.Anirudh-K96 ];
  };
})
