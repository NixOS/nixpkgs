{
  lib,
  stdenvNoCC,
  fetchzip,
  fetchFromGitHub,
  butler,
  electron,
  steam-run,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  writeScript,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "itch";
  version = "26.22.0";
  setupVersion = "1.31.0";

  src = fetchzip {
    url = "https://github.com/itchio/itch/releases/download/v${finalAttrs.version}/itch-v${finalAttrs.version}-linux-amd64.tar.gz";
    stripRoot = false;
    hash = "sha256-thje9qhdG+WuZs8HD9Fvq+sdIRh69bcaZwnZocJntmc=";
  };

  itch-setup = fetchzip {
    url = "https://broth.itch.zone/itch-setup/linux-amd64/${finalAttrs.setupVersion}/archive.zip";
    stripRoot = false;
    hash = "sha256-VMwDPcoZ5+oChD4ftl4Tj+dSmwu2X0AZV0uTRHmZib4=";
  };

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "itch";
      exec = "itch %U";
      tryExec = "itch";
      icon = "itch";
      desktopName = "itch";
      mimeTypes = [
        "x-scheme-handler/itchio"
        "x-scheme-handler/itch"
      ];
      comment = "Install and play itch.io games easily";
      categories = [ "Game" ];
    })
  ];

  # As taken from https://aur.archlinux.org/cgit/aur.git/tree/PKGBUILD?h=itch-bin
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/itch/resources/app
    cp -r resources/app "$out/share/itch/resources/"

    install -Dm644 LICENSE -t "$out/share/licenses/$pkgname/"
    install -Dm644 LICENSES.chromium.html -t "$out/share/licenses/$pkgname/"

    for icon in ${finalAttrs.src}/release/images/itch-icons/icon*.png
    do
      iconsize="''${icon#${finalAttrs.src}/release/images/itch-icons/icon}"
      iconsize="''${iconsize%.png}"
      icondir="$out/share/icons/hicolor/''${iconsize}x''${iconsize}/apps/"
      install -Dm644 "$icon" "$icondir/itch.png"
    done

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper ${steam-run}/bin/steam-run $out/bin/itch \
      --add-flags ${electron}/bin/electron \
      --add-flags $out/share/itch/resources/app \
      --set BROTH_USE_LOCAL butler,itch-setup \
      --prefix PATH : ${butler}/bin/:${finalAttrs.itch-setup}
  '';

  passthru.updateScript = writeScript "update-${finalAttrs.pname}" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p common-updater-scripts curl
    version="$(curl -s https://broth.itch.zone/itch/linux-amd64/LATEST)"
    setupversion="$(curl -s https://broth.itch.zone/itch-setup/linux-amd64/LATEST)"
    update-source-version ${finalAttrs.pname} "$version"
    update-source-version ${finalAttrs.pname} "$setupversion" --version-key=setupVersion --source-key=itch-setup
  '';

  meta = {
    description = "Best way to play itch.io games";
    homepage = "https://github.com/itchio/itch";
    changelog = "https://github.com/itchio/itch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    maintainers = with lib.maintainers; [ pasqui23 ];
    mainProgram = "itch";
  };
})
