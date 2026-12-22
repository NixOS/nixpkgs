{
  lib,
  stdenvNoCC,
  fetchFromCodeberg,
  makeDesktopItem,
  copyDesktopItems,
  makeWrapper,
  renpyMinimal,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "katawa-shoujo-re-engineered";
  # Use unstable to fix https://codeberg.org/fhs/katawa-shoujo-re-engineered/issues/238
  version = "2.0.5-unstable-2026-11-28";

  src = fetchFromCodeberg {
    # GitHub mirror at fleetingheart/ksre
    owner = "fhs";
    repo = "katawa-shoujo-re-engineered";
    rev = "dc09f031ec210f69a7f88c7d1a8544fc30d02f32";
    hash = "sha256-nxQltMiuf/+M90MdTePt3mabVAXmPvodsAf7N4wmyzc=";
  };

  desktopItems = [
    (makeDesktopItem {
      name = "katawa-shoujo-re-engineered";
      desktopName = "Katawa Shoujo: Re-Engineered";
      type = "Application";
      icon = "katawa-shoujo-re-engineered";
      categories = [ "Game" ];
      exec = "katawa-shoujo-re-engineered";
    })
  ];

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
    renpyMinimal
  ];

  postPatch = ''
    substituteInPlace game/config.rpy --replace-fail 0.0.0-localbuild ${finalAttrs.version}
  '';

  buildPhase = ''
    runHook preBuild

    renpy . compile
    rm -r game/saves

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    phome=$out/share/kataswa-shoujo-re-engineered
    mkdir -p $phome
    cp -r game $phome
    find $phome -type f -name "*.rpy" -delete
    makeWrapper ${lib.getExe renpyMinimal} $out/bin/katawa-shoujo-re-engineered \
      --add-flags $phome --add-flags run
    install -D $src/web-icon.png $out/share/icons/hicolor/512x512/apps/katawa-shoujo-re-engineered.png

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fan-made modernization of the classic visual novel Katawa Shoujo";
    homepage = "https://www.fhs.sh/projects";
    license = with lib.licenses; [
      # code
      mpl20
      # assets from the original game
      cc-by-nc-nd-30
    ];
    mainProgram = "katawa-shoujo-re-engineered";
    maintainers = with lib.maintainers; [
      quantenzitrone
      rapiteanu
      ulysseszhan
    ];
    platforms = renpyMinimal.meta.platforms;
  };
})
