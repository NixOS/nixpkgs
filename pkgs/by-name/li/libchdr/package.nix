{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  zlib,
  zstd,
}:

stdenv.mkDerivation {
  pname = "libchdr";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "rtissera";
    repo = "libchdr";
    rev = "72db197125ab29f1ef3bec4066884ec0e10851c8";
    hash = "sha256-acBxiUhEc/PAaXzXCCBXuwUR3AN3Zh0innN3vyksXac=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    zlib
    zstd
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeBool "INSTALL_STATIC_LIBS" stdenv.hostPlatform.isStatic)
    (lib.cmakeBool "WITH_SYSTEM_ZLIB" true)
    (lib.cmakeBool "WITH_SYSTEM_ZSTD" true)
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ];

  meta = {
    description = "Standalone library for reading MAME's CHDv1-v5 formats";
    homepage = "https://github.com/rtissera/libchdr";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ aleksana ];
    platforms = lib.platforms.all;
  };
}
