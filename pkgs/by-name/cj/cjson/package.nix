{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchDebianPatch,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cjson";
  version = "1.7.19";

  src = fetchFromGitHub {
    owner = "DaveGamble";
    repo = "cJSON";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WjgzokT9aHJ7dB40BtmhS7ur1slTuXmemgDimZHLVQM=";
  };

  patches = [
    (fetchDebianPatch {
      pname = "cjson";
      version = "1.7.19";
      debianRevision = "4";
      patch = "0002-CVE-2026-16554.patch";
      hash = "sha256-xg6p7T5xnAzWhLq49iqs/9carRpHjl2S2sMMjfvr3g4=";
    })
    (fetchDebianPatch {
      pname = "cjson";
      version = "1.7.19";
      debianRevision = "4";
      patch = "0004-CVE-2026-67215.patch";
      hash = "sha256-kik2gEw4xbmGZ9yc1PXT/5LeONFLKIfEAeMkM6/FEy4=";
    })
    (fetchDebianPatch {
      pname = "cjson";
      version = "1.7.19";
      debianRevision = "4";
      patch = "0005-CVE-2026-67216.patch";
      hash = "sha256-RJv/TPogSfLX44yefT+dO/kZTRxnXJCI9836o4PgsGQ=";
    })
    (fetchDebianPatch {
      pname = "cjson";
      version = "1.7.19";
      debianRevision = "4";
      patch = "0006-CVE-2026-67217.patch";
      hash = "sha256-AAPssemSiyblTwLg3FCEuut+IkqwV1SgKcz2yGTjBG4=";
    })
  ];

  nativeBuildInputs = [ cmake ];

  strictDeps = true;

  cmakeFlags = lib.optional (stdenv.cc.isClang && !stdenv.hostPlatform.isDarwin) (
    lib.cmakeBool "ENABLE_CUSTOM_COMPILER_FLAGS" false
  );

  postPatch =
    # cJSON actually uses C99 standard, not C89
    # https://github.com/DaveGamble/cJSON/issues/275
    ''
      substituteInPlace CMakeLists.txt --replace-fail -std=c89 -std=c99
    ''
    # Fix the build with CMake 4.
    #
    # See:
    # * <https://github.com/DaveGamble/cJSON/issues/946>
    # * <https://github.com/DaveGamble/cJSON/pull/935>
    # * <https://github.com/DaveGamble/cJSON/pull/949>
    + ''
      substituteInPlace CMakeLists.txt \
        --replace-fail \
          'cmake_minimum_required(VERSION 3.0)' \
          'cmake_minimum_required(VERSION 3.10)'
    '';

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/DaveGamble/cJSON";
    description = "Ultralightweight JSON parser in ANSI C";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.matthiasbeyer ];
    platforms = lib.platforms.windows ++ lib.platforms.unix;
    pkgConfigModules = [ "libcjson" ];
    cmakeConfigModules = [ "cJSON" ];
  };
})
