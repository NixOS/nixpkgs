{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  qttools,
  cpp-utilities,
  qtbase,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qtutilities";
  version = "6.24.0";

  src = fetchFromGitHub {
    owner = "Martchus";
    repo = "qtutilities";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zxBHqiApYz+HqO8lumdKAlHP0lfBV6oqX0LddwDpbVc=";
  };

  patches = [
    # Qt's CMake module for the Qt Quick Controls "macOS" style is called
    # QuickControls2Macos, not QuickControls2macOS, see
    # https://github.com/Martchus/qtutilities/pull/18
    (fetchpatch {
      name = "fix-quick-controls-style-module-name.patch";
      url = "https://github.com/Martchus/qtutilities/commit/4ab34adf6d8ab95cce2c49bf4ee3478eb9981fae.diff";
      hash = "sha256-w4fD73eiDZMy2iZtDykAAdI0GT4/9PptCxbiQPX5ZP4=";
    })
  ];

  nativeBuildInputs = [
    cmake
    qttools
  ];
  buildInputs = [
    qtbase
    cpp-utilities
  ];

  cmakeFlags = [
    "-DQT_PACKAGE_PREFIX=Qt${lib.versions.major qtbase.version}"
    "-DBUILD_SHARED_LIBS=ON"
  ];

  dontWrapQtApps = true;

  meta = {
    homepage = "https://github.com/Martchus/qtutilities";
    description = "Common Qt related C++ classes and routines used by @Martchus' applications such as dialogs, widgets and models Topics";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ doronbehar ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
