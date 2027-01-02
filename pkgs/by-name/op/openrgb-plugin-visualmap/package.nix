{
  lib,
  stdenv,
  fetchFromGitLab,
  pkg-config,
  qt6Packages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openrgb-plugin-visualmap";
  version = "1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitLab {
    owner = "OpenRGBDevelopers";
    repo = "OpenRGBVisualMapPlugin";
    tag = "release_${finalAttrs.version}";
    hash = "sha256-3gkshCvoOfneLO8IlXRGAxie+r6BYH+Tmrz6A5vkZgo=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    pkg-config
    qt6Packages.qmake
    qt6Packages.wrapQtAppsHook
  ];

  buildInputs = [
    qt6Packages.qtbase
  ];

  doCheck = true;

  meta = {
    homepage = "https://gitlab.com/OpenRGBDevelopers/OpenRGBVisualMapPlugin";
    description = "OpenRGB plugin for arranging RGB devices on a visual grid map";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ AhmedAmr ];
    platforms = lib.platforms.linux;
  };
})
