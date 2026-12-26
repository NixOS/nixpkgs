{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  lzo,
  qt6,
  xz,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "hexwalk";
  version = "2.2.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "gcarmix";
    repo = "HexWalk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BzgDW1v5BjI5jsRQZ6VPzcFsLQTP58/hg4he5p28cYM=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    lzo
    qt6.qtbase
    qt6.qtcharts
    xz
  ];

  meta = {
    description = "Hex Viewer/Editor/Analyzer";
    homepage = "https://www.hexwalk.com/";
    changelog = "https://github.com/gcarmix/HexWalk/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "hexwalk";
  };
})
