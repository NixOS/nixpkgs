{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  pkg-config,
  libuuid,
  openjdk,
  gperftools,
  gtest,
  uhdm,
  antlr4,
  capnproto,
  nlohmann_json,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "surelog";
  version = "2.3";

  src = fetchFromGitHub {
    owner = "chipsalliance";
    repo = "surelog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qHy5NxiILKYXDlqqIAXj4JgjheOOihEco8HbTgymXsw=";
    fetchSubmodules = false; # we use all dependencies from nix
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    openjdk
    (python3.withPackages (
      p: with p; [
        psutil
        orderedmultidict
      ]
    ))
    gtest
    antlr4
  ];

  buildInputs = [
    libuuid
    uhdm
    capnproto
    antlr4.runtime.cpp
    nlohmann_json
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ gperftools ];

  cmakeFlags = [
    "-DSURELOG_USE_HOST_CAPNP=On"
    "-DSURELOG_USE_HOST_UHDM=On"
    "-DSURELOG_USE_HOST_GTEST=On"
    "-DSURELOG_USE_HOST_ANTLR=On"
    "-DSURELOG_USE_HOST_JSON=On"
    "-DANTLR_JAR_LOCATION=${antlr4.jarLocation}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ "-DSURELOG_WITH_TCMALLOC=Off" ];

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    make -j $NIX_BUILD_CORES UnitTests
    ctest --output-on-failure
    runHook postCheck
  '';

  meta = {
    description = "Mixed HDL (SV-2023 and VHDL-2019) Pre-processor, Parser, Elaborator, UHDM Compiler";
    homepage = "https://github.com/chipsalliance/Surelog";
    license = lib.licenses.asl20;
    mainProgram = "surelog";
    maintainers = with lib.maintainers; [
      matthuszagh
      hzeller
    ];
    platforms = lib.platforms.all;
  };
})
