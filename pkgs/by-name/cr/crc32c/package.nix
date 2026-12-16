{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  gflags,
  staticOnly ? stdenv.hostPlatform.isStatic,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "crc32c";
  version = "1.1.2";

  src = fetchFromGitHub {
    owner = "google";
    repo = "crc32c";
    tag = finalAttrs.version;
    hash = "sha256-MYJwwlEPUbT+GhLkfAT1zD+v0e+4Gs7pygm7uc8daDA=";
    fetchSubmodules = true;
  };

  patches = [
    (fetchpatch {
      name = "crc32c-fix-cmake-4.patch";
      url = "https://github.com/google/crc32c/commit/2bbb3be42e20a0e6c0f7b39dc07dc863d9ffbc07.patch";
      excludes = [ "third_party/*" ];
      hash = "sha256-XYH0Mwvmf8RkXscVo6pAejTbRmVl9tY+lpp1sqbNXa0=";
    })
  ];

  nativeBuildInputs = [ cmake ];
  buildInputs = [ gflags ];

  strictDeps = true;

  env.NIX_CFLAGS_COMPILE = toString (
    lib.optional stdenv.hostPlatform.isAarch64 "-march=armv8-a+crc"
    # TODO: probably fixed for version > 1.1.2
    ++ lib.optional stdenv.cc.isClang "-Wno-error=character-conversion"
  );

  cmakeFlags = [
    (lib.cmakeBool "CRC32C_INSTALL" true)
    (lib.cmakeBool "CRC32C_BUILD_TESTS" finalAttrs.finalPackage.doInstallCheck)
    (lib.cmakeBool "CRC32C_BUILD_BENCHMARKS" false)
    (lib.cmakeBool "CRC32C_USE_GLOG" false)
    (lib.cmakeBool "INSTALL_GTEST" false)
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!staticOnly))
  ];

  doCheck = false;
  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    ctest

    runHook postInstallCheck
  '';

  postFixup = ''
    # fix bogus include paths
    for f in $(find $out/lib/cmake -name '*.cmake'); do
      substituteInPlace "$f" --replace "\''${_IMPORT_PREFIX}/$out/include" "\''${_IMPORT_PREFIX}/include"
    done
  '';

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/google/crc32c";
    description = "CRC32C implementation with support for CPU-specific acceleration instructions";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ cpcloud ];
    cmakeConfigModules = [ "Crc32c" ];
  };
})
