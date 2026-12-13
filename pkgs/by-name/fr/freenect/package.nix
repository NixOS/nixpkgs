{
  stdenv,
  lib,
  fetchFromGitHub,
  bashNonInteractive,
  cmake,
  libusb1,
  pkg-config,
  libglut,
  libGLU,
  libGL,
  libxi,
  libxmu,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "freenect";
  version = "0.7.5";

  src = fetchFromGitHub {
    owner = "OpenKinect";
    repo = "libfreenect";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-PpJGFWrlQ5sK7TJxQNoPujw1MxWRjphvblwOqnF+mSg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    libusb1
    libglut
    libGLU
    libGL
    libxi
    libxmu
    bashNonInteractive # Shebang of fakenect
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  # see https://aur.archlinux.org/cgit/aur.git/commit/PKGBUILD?h=libfreenect&id=0d17db49ba64bcb9e3a4eed61cf55c9a5ceb97f1
  patchPhase =
    lib.concatMapStrings
      (x: ''
        substituteInPlace ${x} --replace "{GLUT_LIBRARY}" "{GLUT_LIBRARIES}"
      '')
      [
        "examples/CMakeLists.txt"
        "wrappers/cpp/CMakeLists.txt"
      ];

  meta = {
    description = "Drivers and libraries for the Xbox Kinect device on Windows, Linux, and macOS";
    homepage = "https://github.com/OpenKinect/libfreenect";
    license = with lib.licenses; [
      gpl2
      asl20
    ];
    maintainers = with lib.maintainers; [ bennofs ];
    platforms = with lib.platforms; linux ++ darwin;
  };
})
