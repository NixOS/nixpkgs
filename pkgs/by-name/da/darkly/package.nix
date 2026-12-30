{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  kdePackages,
  qt6,
  gitUpdater,
  withKwinEffect ? false, # for floating titlebar on plasma
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "darkly";
  version = "0.6.4";

  src = fetchFromGitHub {
    owner = "Bali10050";
    repo = "Darkly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-onvfZnApohdVzPUNihaSodby/3EXLmN341+1gZw8X+M=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    qt6.wrapQtAppsHook
    kdePackages.extra-cmake-modules
  ];

  buildInputs =
    with kdePackages;
    [
      qtbase
      kconfig
      kcoreaddons
      kcmutils
      kguiaddons
      ki18n
      kiconthemes
      kwindowsystem
      kcolorscheme
      kdecoration
      kirigami
    ]
    ++ lib.optional withKwinEffect kdePackages.kwin;

  cmakeFlags = [
    "-DBUILD_QT5=OFF"
    "-DBUILD_QT6=ON"
    "-DWITH_KWIN_EFFECT=${if withKwinEffect then "ON" else "OFF"}"
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    description = "Modern style for Qt applications (fork of Lightly)";
    homepage = "https://github.com/Bali10050/Darkly";
    changelog = "https://github.com/Bali10050/Darkly/releases/tag/v${finalAttrs.version}";
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ pluiedev ];
    mainProgram = "darkly-settings6";
  };
})
