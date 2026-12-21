{
  stdenv,
  cmake,
  fetchFromGitLab,
  lib,
  kdePackages,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kgeotag";
  version = "2.0.0";

  src = fetchFromGitLab {
    domain = "invent.kde.org";
    repo = "kgeotag";
    owner = "graphics";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u/5449cOOn7yoD1a2wd64es0AGaUOVrD9GIUzWecbc0=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    kdePackages.libkexiv2
    kdePackages.marble
    qt6.qtwebengine
  ];

  meta = {
    homepage = "https://kgeotag.kde.org/";
    description = "Stand-alone photo geotagging program";
    changelog = "https://invent.kde.org/graphics/kgeotag/-/blob/master/CHANGELOG.rst";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ cimm ];
    mainProgram = "kgeotag";
  };
})
