{
  stdenv,
  lib,
  fetchurl,
  fetchFromGitHub,
  cmake,
  python3,
  rustPlatform,
  cargo,
  rustc,
  SDL2,
  fltk,
  lua5_3,
  libGL,
  libGLU,
  miniaudio,
  rapidjson,
  sol2,
  gtest,
}:

let
  stringTheory = fetchurl {
    url = "https://github.com/zrax/string_theory/archive/3.9.tar.gz";
    hash = "sha256-m7CpaXMZlkR5+BPZxh48Wh9X9+ilvG2xTLp0ia3cP0k=";
  };

  magicEnum = fetchurl {
    url = "https://github.com/Neargye/magic_enum/archive/v0.8.2.zip";
    hash = "sha256-oQ+mUDB8YJULcSploz+0bprJbqclhc+p/Pmsn1AsAes=";
  };

  # sol2 3.5.0 does not compile with GCC >= 15; upstream ja2 carries these
  # fixes in dependencies/lib-sol2/getter/gcc-15.patch for its vendored copy.
  sol2' = sol2.overrideAttrs (prevAttrs: {
    patches = (prevAttrs.patches or [ ]) ++ [ ./sol2-gcc-15.patch ];
  });
in
stdenv.mkDerivation rec {
  pname = "ja2-stracciatella";
  version = "0.22.1";

  src = fetchFromGitHub {
    owner = "ja2-stracciatella";
    repo = "ja2-stracciatella";
    tag = "v${version}";
    hash = "sha256-26fOolu6Ru/0Xs4qLJfGLW1H5nekidyL0KHzpwMW/Y0=";
  };

  patches = [
    # Note: this patch is only relevant for darwin
    ./dont-use-vendored-sdl2.patch
  ];

  postPatch = ''
    # Patch dependencies that are usually loaded by url
    substituteInPlace dependencies/lib-string_theory/builder/CMakeLists.txt.in \
      --replace-fail ${stringTheory.url} file://${stringTheory}
    substituteInPlace dependencies/lib-magic_enum/getter/CMakeLists.txt.in \
      --replace-fail ${magicEnum.url} file://${magicEnum}
  '';

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    python3
    rustPlatform.cargoSetupHook
    cargo
    rustc
  ];

  buildInputs = [
    SDL2
    fltk
    lua5_3
    libGL
    libGLU
    rapidjson
    sol2'
    gtest
  ];

  # ja2 includes `<miniaudio.h>` and `extras/stb_vorbis.c` relative to
  # MINIAUDIO_INCLUDE_DIR, but miniaudio's CMake install does not ship
  # stb_vorbis.c. Assemble a complete include tree in the build directory.
  preConfigure = ''
    miniaudioInclude=$NIX_BUILD_TOP/miniaudio-include
    mkdir -p "$miniaudioInclude"
    cp -r --no-preserve=mode ${lib.getDev miniaudio}/include/miniaudio/. "$miniaudioInclude/"
    cp ${miniaudio.src}/extras/stb_vorbis.c "$miniaudioInclude/extras/stb_vorbis.c"
    cmakeFlagsArray+=("-DMINIAUDIO_INCLUDE_DIR=$miniaudioInclude")
  '';

  cargoRoot = "rust";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-57WTdQDBvPLr76qlFqute6720NMAwyCdni+EYiaAn6s=";
  };

  cmakeFlags = [
    (lib.cmakeBool "FLTK_SKIP_FLUID" true) # otherwise `find_package(FLTK)` fails
    (lib.cmakeBool "LOCAL_LUA_LIB" false)
    (lib.cmakeBool "LOCAL_MINIAUDIO_LIB" false)
    (lib.cmakeBool "LOCAL_RAPIDJSON_LIB" false)
    (lib.cmakeBool "LOCAL_SOL_LIB" false)
    (lib.cmakeBool "LOCAL_GTEST_LIB" false)
    (lib.cmakeFeature "EXTRA_DATA_DIR" "${placeholder "out"}/share/ja2")
  ];

  doInstallCheck = true;

  installCheckPhase = ''
    HOME=$(mktemp -d) $out/bin/ja2 -unittests
  '';

  meta = {
    description = "Jagged Alliance 2, with community fixes";
    license = lib.licenses.mkLicense {
      shortName = "strategyFirst";
      fullName = "Strategy First Inc. Source Code License Agreement";
      url = "https://github.com/ja2-stracciatella/ja2-stracciatella/blob/master/SFI%20Source%20Code%20license%20agreement.txt";
      free = false;
    };
    homepage = "https://ja2-stracciatella.github.io/";
    maintainers = [ lib.maintainers.bendlas ];
  };
}
