{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  kwindowsystem,
  kguiaddons,
  liblxqt,
  libqtxdg,
  lxqt-build-tools,
  lxqt-themes,
  qtsvg,
  qttools,
  qtwayland,
  wrapQtAppsHook,
  gitUpdater,
}:

stdenv.mkDerivation rec {
  pname = "lxqt-clip";
  version = "2.5.0";

  src = fetchFromGitHub {
    owner = "lxqt";
    repo = "lxqt-clip";
    rev = version;
    hash = "sha256-g+gv4OJhqyUvPcpD7tXR6DovwROCUPB7k7M6HAaRI80=";
  };

  nativeBuildInputs = [
    cmake
    lxqt-build-tools
    qttools
    wrapQtAppsHook
  ];

  buildInputs = [
    kwindowsystem
    kguiaddons
    liblxqt
    libqtxdg
    qtsvg
    qtwayland
  ];

  passthru.updateScript = gitUpdater { };

  meta = {
    homepage = "https://github.com/lxqt/lxqt-clip";
    description = "LXQt clipboard history applet";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.lxqt ];
  };
}
