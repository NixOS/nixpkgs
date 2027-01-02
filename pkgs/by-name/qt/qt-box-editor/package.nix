{
  lib,
  stdenv,
  fetchFromGitHub,
  libsForQt5,
  leptonica,
  tesseract4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qt-box-editor";
  version = "1.13";

  src = fetchFromGitHub {
    owner = "zdenop";
    repo = "qt-box-editor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3dWnAu0CLO3atjbC1zJEnL3vzsIEecDDDhW3INMfCv4=";
  };

  nativeBuildInputs = [
    libsForQt5.qmake
    libsForQt5.wrapQtAppsHook
  ];

  buildInputs = [
    libsForQt5.qtbase
    libsForQt5.qtsvg
    leptonica
    tesseract4
  ];

  # https://github.com/zdenop/qt-box-editor/issues/87
  postPatch = ''
    sed -i '/allheaders.h/a#include <leptonica/pix_internal.h>' src/TessTools.h

    substituteInPlace qt-box-editor.pro \
      --replace '-llept' '-lleptonica'
  '';

  meta = {
    description = "Editor of tesseract-ocr box files";
    mainProgram = "qt-box-editor-1.12rc1";
    homepage = "https://github.com/zdenop/qt-box-editor";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.costrouc ];
    platforms = lib.platforms.all;
  };
})
