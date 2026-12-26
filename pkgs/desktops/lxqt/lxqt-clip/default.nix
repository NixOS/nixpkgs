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
  qtsvg,
  qttools,
  qtwayland,
  wrapQtAppsHook,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lxqt-clip";
  version = "2.5.0";

  src = fetchFromGitHub {
    owner = "lxqt";
    repo = "lxqt-clip";
    tag = finalAttrs.version;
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
    mainProgram = "lxqt-clip";
    teams = [ lib.teams.lxqt ];
  };
})
