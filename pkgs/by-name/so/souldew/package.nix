{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  electron_43,
  jre,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "souldew";
  version = "3.3.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "souldewapp";
    repo = "souldew";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TtwyjGjHgzmzQQyQJK0hrPTh9uF0IGgEeRCLxlCHz3A=";
  };

  npmDepsHash = "sha256-TCOYm0iZkdjboU0Jcte9ocYyvMOztcWq9EMsSjd+IlI=";

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
  };

  npmInstallFlags = [ "--omit=dev" ];
  dontNpmBuild = true;

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/souldew
    cp -r electron server shared web tools package.json node_modules $out/share/souldew/

    install -Dm644 build/icon.png $out/share/icons/hicolor/512x512/apps/souldew.png
    install -Dm644 build/icon.svg $out/share/icons/hicolor/scalable/apps/souldew.svg

    makeWrapper ${lib.getExe electron_43} $out/bin/souldew \
      --add-flags "$out/share/souldew" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --prefix PATH : "${lib.makeBinPath [ jre ]}"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "souldew";
      desktopName = "souldew";
      comment = "Pokémon SoulLinks and Nuzlockes with a built-in emulator";
      exec = "souldew %U";
      icon = "souldew";
      categories = [ "Game" ];
      keywords = [
        "Pokemon"
        "Pokémon"
        "SoulLink"
        "Nuzlocke"
        "Emulator"
        "Randomizer"
      ];
      startupWMClass = "souldew";
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Pokemon SoulLinks and solo Nuzlockes with a built-in emulator, live tracking, randomizer, and real-time sync";
    homepage = "https://github.com/souldewapp/souldew";
    changelog = "https://github.com/souldewapp/souldew/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ guilhermepsf ];
    mainProgram = "souldew";
    platforms = lib.platforms.linux;
  };
})
