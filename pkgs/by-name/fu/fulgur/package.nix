{
  lib,
  stdenv,
  fetchurl,
  cmake,
  ninja,
  pkg-config,
  libarchive,
  testers,
  nix-update-script,
  fulgur,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fulgur";
  version = "0.1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/aesxsc/fulgur/releases/download/v${finalAttrs.version}/fulgur-${finalAttrs.version}.tar.gz";
    hash = "sha256-MoIPwx8y6g7/ARSQsmTIcfsUv9jyqSjXHTGbRSBLFMQ=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    libarchive
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" false)
    (lib.cmakeBool "FULGUR_BUILD_CLI" true)
    (lib.cmakeBool "FULGUR_ARCHIVE" true)
    (lib.cmakeBool "FULGUR_CUDA" false)
    (lib.cmakeBool "BUILD_TESTING" false)
  ];

  passthru = {
    tests.version = testers.testVersion {
      package = fulgur;
      command = "fulgur --version";
      version = "fulgur ${finalAttrs.version}";
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Lossless GPU and CPU compressor for files, streams, and directories";
    homepage = "https://github.com/aesxsc/fulgur";
    changelog = "https://github.com/aesxsc/fulgur/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = [ ];
    mainProgram = "fulgur";
    platforms = lib.platforms.unix;
  };
})
