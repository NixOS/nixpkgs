{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ogre,
  freetype,
  boost,
  expat,
  libiconv,
  unstableGitUpdater,
  writeShellScript,
}:

stdenv.mkDerivation {
  pname = "cegui";
  version = "0.8.7-unstable-2025-04-06";

  src = fetchFromGitHub {
    owner = "paroj";
    repo = "cegui";
    rev = "a630bcc3f1e4b66edcf0fd00edcb9b29ad8446a3";
    hash = "sha256-9lZ7eBwmxZ33XNDJXQ2lbCcH5JyH0KoY1mj/g+2HOJs=";
  };

  patches = [
    ./cmake-minimum-required.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    ogre
    freetype
    boost
    expat
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  cmakeFlags = [
    "-DCEGUI_OPTION_DEFAULT_IMAGECODEC=OgreRenderer-0"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isDarwin) [
    "-DCMAKE_OSX_ARCHITECTURES=${stdenv.hostPlatform.darwinArch}"
    (lib.cmakeFeature "CEGUI_APPLE_DYLIB_INSTALL_PATH" "${placeholder "out"}/lib")
    # the sample app bundle has symlinks to the build directory
    (lib.cmakeBool "CEGUI_SAMPLES_ENABLED" false)
  ];

  passthru.updateScript = unstableGitUpdater {
    branch = "v0";
    # v0-8-7 -> 0.8.7
    tagConverter = writeShellScript "cegui-tag-converter.sh" ''
      sed -e 's/^v//g' -e 's/-/./g'
    '';
  };

  meta = {
    homepage = "https://github.com/paroj/cegui";
    description = "C++ Library for creating GUIs";
    mainProgram = "CEGUISampleFramework-0.9999";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
}
