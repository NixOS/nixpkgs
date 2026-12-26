{
  lib,
  stdenv,
  fetchurl,
  jre,
  makeBinaryWrapper,
  copyDesktopItems,
  makeDesktopItem,
  desktopToDarwinBundle,
  unzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "logisim-ita";
  version = "2.16.2.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/Logisim-Ita/Logisim/releases/download/v${finalAttrs.version}/Logisim-ITA.jar";
    hash = "sha256-nrGq5eh88Mbkr4Rd3gBiQzjG3OJdlFtkgsrQF6psuzQ=";
  };

  dontUnpack = true;

  nativeBuildInputs = [
    makeBinaryWrapper
    copyDesktopItems
    unzip
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "logisim-ita";
      desktopName = "Logisim ITA";
      exec = "logisim-ita";
      icon = "logisim-ita";
      comment = finalAttrs.meta.description;
      categories = [ "Education" ];
    })
  ];

  installPhase = ''
    runHook preInstall

    makeWrapper ${jre}/bin/java "$out/bin/logisim-ita" --add-flags "-jar $src"

    unzip "$src" resources/logisim/img/logisim-icon-128.png
    install -Dm444 resources/logisim/img/logisim-icon-128.png \
      "$out/share/icons/hicolor/128x128/apps/logisim-ita.png"

    runHook postInstall
  '';

  meta = {
    description = "Italian fork of Logisim, a digital logic circuit simulator";
    homepage = "https://github.com/Logisim-Ita/Logisim";
    changelog = "https://github.com/Logisim-Ita/Logisim/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ kaypes ];
    mainProgram = "logisim-ita";
    platforms = lib.platforms.unix;
  };
})
