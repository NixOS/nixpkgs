{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  abseil-cpp,
  cmake,
  ctestCheckHook,
  gtest,
  python3,
  bashNonInteractive,
  re2,
  spirv-headers,
  testers,
}:

let
  effcee-src = fetchFromGitHub {
    owner = "google";
    repo = "effcee";
    rev = "910ed15722d5d05c9d71ecf36c1a22243cb79b02";
    hash = "sha256-l6MbPrPHqpeov4QSO/rmIuPcFqnlLJ5kTusNqZM5mFM=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "spirv-tools";
  version = "1.4.370.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "SPIRV-Tools";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-1sJgW3fNrmXk64nsWwnVbkICUiRppoNNu08mJd7fyY0=";
  };

  patches = [
    # https://github.com/KhronosGroup/SPIRV-Tools/pull/6483
    ./0001-Fix-generated-pkg-config-modules-with-absolute-insta.patch

    # backport validation for SPV_AMDX_multi_level_acceleration_structure so glslang tests pass
    (fetchpatch {
      url = "https://github.com/KhronosGroup/SPIRV-Tools/commit/bae21b0eccf2959ae63addd37723403a30eb1070.diff";
      hash = "sha256-48wKxJw88yUFkCPvQ4a3bf+onxtOt0cUQypQmCh+sD0=";
    })
  ]
  # The cmake options are sufficient for turning on static building, but not
  # for disabling shared building, just trim the shared lib from the CMake
  # description
  ++ lib.optional stdenv.hostPlatform.isStatic ./no-shared-libs.patch;

  # Can't pass this location via flags
  postPatch = lib.optionalString finalAttrs.finalPackage.doCheck ''
    ln -vs ${effcee-src} external/effcee
  '';

  outputs = [
    "out"
    "lib"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    python3
  ];

  buildInputs = lib.optional (lib.meta.availableOn stdenv.hostPlatform bashNonInteractive) bashNonInteractive;

  nativeCheckInputs = [
    ctestCheckHook
  ];

  strictDeps = true;

  cmakeFlags = [
    (lib.cmakeFeature "SPIRV-Headers_SOURCE_DIR" "${spirv-headers}")
    # Avoid blanket -Werror to evade build failures on less
    # tested compilers.
    (lib.cmakeBool "SPIRV_WERROR" false)
    (lib.cmakeBool "SPIRV_SKIP_TESTS" (!finalAttrs.finalPackage.doCheck))
  ]
  ++ lib.optionals finalAttrs.finalPackage.doCheck [
    (lib.cmakeFeature "absl_SOURCE_DIR" "${abseil-cpp.src}")
    (lib.cmakeFeature "GMOCK_DIR" "${gtest.src}")
    (lib.cmakeFeature "RE2_SOURCE_DIR" "${re2.src}")
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  disabledTests = lib.optionals (!stdenv.hostPlatform.isLittleEndian) [
    # Likely fixed by https://github.com/KhronosGroup/SPIRV-Tools/pull/5302
    "spirv-tools-test_spirv_unit_test_tools_objdump"
  ];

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
    description = "SPIR-V Tools project provides an API and commands for processing SPIR-V modules";
    homepage = "https://github.com/KhronosGroup/SPIRV-Tools";
    license = lib.licenses.asl20;
    platforms = with lib.platforms; unix ++ windows;
    maintainers = [ lib.maintainers.ralith ];
    pkgConfigModules = [
      "SPIRV-Tools"
      "SPIRV-Tools-shared"
    ];
    cmakeConfigModules = [
      "SPIRV-Tools"
    ];
  };
})
