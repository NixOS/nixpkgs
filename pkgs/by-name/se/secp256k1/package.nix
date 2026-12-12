{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "secp256k1";

  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "bitcoin-core";
    repo = "secp256k1";
    tag = "v${finalAttrs.version}";
    hash = "sha256-748wsQsZpbZPVVNBhCQW7xbsR8XkRu2Ikx6s/Dl1elg=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    # Workaround for upstream GeneratePkgConfigFile.cmake prepending prefix to
    # absolute GNUInstallDirs paths (https://github.com/bitcoin-core/secp256k1/pull/2015)
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeBool "SECP256K1_BUILD_BENCHMARK" false)
    (lib.cmakeBool "SECP256K1_ENABLE_MODULE_RECOVERY" true)
    (lib.cmakeBool "SECP256K1_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "SECP256K1_BUILD_EXHAUSTIVE_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = true;

  meta = {
    description = "Optimized C library for EC operations on curve secp256k1";
    longDescription = ''
      Optimized C library for EC operations on curve secp256k1. Part of
      Bitcoin Core. This library is a work in progress and is being used
      to research best practices. Use at your own risk.
    '';
    homepage = "https://github.com/bitcoin-core/secp256k1";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = with lib.platforms; all;
  };
})
