{
  lib,
  stdenv,
  fetchFromGitHub,
  bison,
  boost,
  buildPackages,
  capnproto,
  cmake,
  doxygen,
  flex,
  fmt,
  ghdl,
  iverilog,
  nix-update-script,
  onetbb,
  pkg-config,
  python3,
  sphinx,
  tomlplusplus,
  verilator,
  yosys,
  zlib,
}:

let
  canExecuteTests = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  darwinDisabledTests = [
    "BNETests.blockedNormalizeNodeDeletionOrphanNodeRemoval"
    "BNETests.normalizeNodeDeletion"
    "ConstantPropagationTests.TestConstantPropagationAND_Hierarchical_duplicated_nested_actions"
    "LoadlessRemoveLogicTests.simple_2_loadless_2_levels"
    "LoadlessRemoveLogicTests.simple_2_loadless_3_levels_bne"
    "ReductionOptTests.testTruthTablesMap_bne"
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "naja";
  version = "0.8.15";

  src = fetchFromGitHub {
    owner = "keplertech";
    repo = "naja";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DzYtIbM3GrGh6AwX873XlGNlCpGwL+AHP7EPEA4E7PM=";
    fetchSubmodules = true;
  };

  outputs = [
    "out"
    "lib"
    "dev"
  ];

  postPatch = ''
    # This is a find module, not a config module, so this doesn't make it get
    # automatically picked up by CMake hooks, but it's better than dumping it
    # at $out/cmake, and this makes it get moved to dev output
    substituteInPlace cmake/CMakeLists.txt \
      --replace-fail 'DESTINATION cmake' 'DESTINATION ''${CMAKE_INSTALL_LIBDIR}/cmake'

    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 3.21)" "cmake_minimum_required(VERSION 4.0)"
  ''
  + (
    if canExecuteTests then
      ''
        patchShebangs --build test/test_utils/diff_files.py

        # Avoid parallel CTest collisions in Nix sandbox where ASLR is disabled and `this` has the same address
        substituteInPlace test/nl/formats/vhdl/VHDLConstructorTest.cpp \
          --replace-fail '#include <zlib.h>' $'#include <zlib.h>\n#include <unistd.h>' \
          --replace-fail \
            'std::to_string(reinterpret_cast<uintptr_t>(this))' \
            '(std::to_string(getpid()) + "-" + std::to_string(reinterpret_cast<uintptr_t>(this)))'
      ''
    # disable building tests for cross build
    else
      ''
        substituteInPlace CMakeLists.txt \
          --replace-fail 'enable_testing()' "" \
          --replace-fail 'add_subdirectory(test)' ""
        substituteInPlace thirdparty/yosys-liberty/CMakeLists.txt \
          --replace-fail 'add_subdirectory(test)' ""
      ''
  );

  env =
    lib.optionalAttrs stdenv.cc.isClang {
      NIX_CFLAGS_COMPILE = "-Wno-character-conversion";
    }
    // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
      # Disable Darwin failing tests (SIGTRAP)
      GTEST_FILTER = "-${lib.concatStringsSep ":" darwinDisabledTests}";
    };

  strictDeps = true;

  nativeBuildInputs = [
    bison
    cmake
    doxygen
    flex
    pkg-config
    sphinx
  ]
  ++ lib.optionals canExecuteTests [
    python3 # test scripts
  ];

  nativeCheckInputs = lib.optionals canExecuteTests [
    ghdl
    iverilog
    verilator
    yosys
  ];

  buildInputs = [
    boost
    capnproto # cmake modules
    flex # include dir
    fmt
    onetbb
    python3
    tomlplusplus
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeBool "SLANG_USE_SYSTEM_FMT" true)
    (lib.cmakeBool "SLANG_USE_SYSTEM_BOOST" true)
    (lib.cmakeBool "SLANG_USE_SYSTEM_TOMLPLUSPLUS" true)
    # provide correct executables for cross
    (lib.cmakeFeature "Python3_EXECUTABLE" (lib.getExe python3.pythonOnBuildForHost))
    # TODO: remove these once capnp cross is fixed properly
    (lib.cmakeFeature "CAPNP_EXECUTABLE" (lib.getExe' buildPackages.capnproto "capnp"))
    (lib.cmakeFeature "CAPNPC_CXX_EXECUTABLE" (lib.getExe' buildPackages.capnproto "capnpc-c++"))
  ];

  doCheck = true;

  preCheck = ''
    # Python's zipfile rejects mtimes before 1980
    find ../test -exec touch -d '1980-01-02' {} +
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Structural Netlist API (and more) for EDA post synthesis flow development";
    homepage = "https://github.com/keplertech/naja";
    changelog = "https://github.com/keplertech/naja/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    teams = [ lib.teams.ngi ];
    mainProgram = "naja_edit";
    platforms = lib.platforms.all;
  };
})
