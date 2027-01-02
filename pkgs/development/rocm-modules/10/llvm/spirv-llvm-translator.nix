{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  spirv-headers,
  spirv-tools,
  llvm,
  lit,
  version,
  rocmLlvmVersion,
  buildTests ? false,
  # for tests
  spirv-llvm-translator,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "spirv-llvm-translator";
  inherit version;

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "SPIRV-LLVM-Translator";
    tag = "therock-${version}";
    hash = "sha256-OQi8TBqJ7K3vE5YSQkNtzAinylfd5QQtOUqiFf/ZDQI=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    llvm
    spirv-tools
  ]
  ++ lib.optionals buildTests [
    lit
  ];

  cmakeFlags = [
    (lib.cmakeFeature "LLVM_DIR" llvm.dev.outPath)
    (lib.cmakeFeature "BASE_LLVM_VERSION" "${lib.versions.majorMinor rocmLlvmVersion}.0")
    (lib.cmakeFeature "LLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR" spirv-headers.src.outPath)
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "LLVM_SPIRV_INCLUDE_TESTS" buildTests)
  ]
  ++ lib.optionals buildTests [
    (lib.cmakeFeature "LLVM_EXTERNAL_LIT" "${lit}/bin/lit")
  ];

  makeFlags = lib.optionals buildTests [
    "test"
  ];

  passthru.tests.spirv-llvm-translatorTested = spirv-llvm-translator.override { buildTests = true; };

  meta = {
    description = "SPIR-V <-> LLVM IR translator (ROCm fork, provides amd-llvm-spirv)";
    homepage = "https://github.com/ROCm/SPIRV-LLVM-Translator";
    license = lib.licenses.ncsa;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.rocm ];
  };
})
