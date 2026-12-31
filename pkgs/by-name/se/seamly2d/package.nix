{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6Packages,
  addDriverRunpath,
  poppler-utils,
  xvfb-run,
  fontconfig,
  xercesc,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "seamly2d";
  version = "2026.12.28.131";

  src = fetchFromGitHub {
    owner = "FashionFreedom";
    repo = "Seamly2D";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cpnFzNr1idbuzEc/WqYjMqsqt5EaCE5pIgDqbDnRxAk=";
  };

  buildInputs = [
    qt6Packages.qtmultimedia
    qt6Packages.qtbase
    poppler-utils
    qt6Packages.qtsvg
    xercesc
  ];

  nativeBuildInputs = [
    addDriverRunpath
    xvfb-run
    fontconfig
    qt6Packages.wrapQtAppsHook
    qt6Packages.qmake
    qt6Packages.qttools
  ];

  postPatch = ''
    substituteInPlace src/app/seamly2d/mainwindowsnogui.cpp \
      --replace-fail 'define PDFTOPS "pdftops"' 'define PDFTOPS "${lib.getBin poppler-utils}/bin/pdftops"'
    substituteInPlace src/libs/vwidgets/export_format_combobox.cpp \
      --replace-fail 'define PDFTOPS "pdftops"' 'define PDFTOPS "${lib.getBin poppler-utils}/bin/pdftops"'
  '';

  qmakeFlags = [
    "PREFIX=/"
    "PREFIX_LIB=/lib"
    "Seamly2D.pro"
    "-r"
    "CONFIG+=noDebugSymbols"
    "CONFIG+=no_ccache"
    "QT_TOOL.lrelease.binary=${lib.getExe' qt6Packages.qttools "lrelease"}"
  ];

  installFlags = [ "INSTALL_ROOT=$(out)" ];

  postInstall = ''
    mv $out/share/seamly2d/* $out/share/.
    rmdir $out/share/seamly2d

    mkdir -p $out/share/mime/packages
    cp dist/debian/seamly2d.sharedmimeinfo $out/share/mime/packages/seamly2d.xml
  '';

  meta = {
    description = "Open source patternmaking software";
    homepage = "https://seamly.io/";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ WhittlesJr ];
  };
})
