{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,

  _7zz,
  calibre,

  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "calibre-bin";
  version = "9.21.0";

  src = fetchurl {
    url = "https://download.calibre-ebook.com/${finalAttrs.version}/calibre-${finalAttrs.version}.dmg";
    hash = "sha256-Q+XzmRqIAK05BGO0ecMWIzTRzLiVrpJ2/pLS8rcVxZ4=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    _7zz
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r calibre.app $out/Applications

    makeWrapper "$out/Applications/calibre.app/Contents/MacOS/calibre" $out/bin/calibre
    makeWrapper "$out/Applications/calibre.app/Contents/MacOS/ebook-convert" $out/bin/ebook-convert

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  preVersionCheck = ''
    export CALIBRE_CONFIG_DIRECTORY=$HOME/calibre
    mkdir -p $CALIBRE_CONFIG_DIRECTORY
  '';

  versionCheckKeepEnvironment = [
    "HOME"
    "CALIBRE_CONFIG_DIRECTORY"
  ];

  versionCheckProgram = "${placeholder "out"}/bin/ebook-convert";

  meta = {
    inherit (calibre.meta)
      homepage
      description
      mainProgram
      longDescription
      changelog
      ;
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      debtquity
      sempiternal-aurora
    ];
    sourceProvenance = [
      lib.sourceTypes.binaryNativeCode
    ];
    platforms = lib.platforms.darwin;
  };
})
