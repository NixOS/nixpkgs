{
  lib,
  stdenv,
  fetchFromGitHub,
  mkLibretroCore,
  python3,
  alsa-lib,
  libGLU,
  libGL,
}:
mkLibretroCore {
  core = "mame";
  version = "0-unstable-2026-12-18";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mame";
    rev = "cc989eb6a2682f4f49ed968cfe24176714c933bf";
    hash = "sha256-MNiZi2ecCgB809Wa36K3gZyWg0bzGisKHKdSZXeUtJQ=";
    fetchSubmodules = true;
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Use the compiler and the deployment target of nixpkgs
    sed -i 3rdparty/genie/build/gmake.darwin/genie.make \
      -e 's/gcc$/cc/; s/g++$/c++/; s/ -mmacosx-version-min=[0-9.]*//'
  '';

  extraNativeBuildInputs = [ python3 ];
  extraBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libGLU
    libGL
  ];
  # Setting this is breaking compilation of src/3rdparty/genie for some reason
  makeFlags = [
    "ARCH="
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Unset, the overrides below are ignored otherwise
    "CROSS_BUILD="
    "OVERRIDE_CC=clang"
    "OVERRIDE_CXX=clang++"
    # Build for arm64 instead of x86_64, without the paths of Xcode
    "CROSS_COMPILE=1"
    "ARCHOPTS="
  ];

  meta = {
    description = "Port of MAME to libretro";
    homepage = "https://github.com/libretro/mame";
    license = with lib.licenses; [
      bsd3
      gpl2Plus
    ];
  };
}
