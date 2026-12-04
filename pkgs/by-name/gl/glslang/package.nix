{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ctestCheckHook,
  gtest,
  python3,
  spirv-headers,
  spirv-tools,
  config,
  testers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "glslang";
  version = "16.6.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "glslang";
    tag = finalAttrs.version;
    hash = "sha256-Dg51nelPWj19Ug1Eo2NFerDoSxEB0mo8VWsRWkNgcn8=";
  };

  outputs = [
    "bin"
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    python3
  ];

  propagatedBuildInputs = [
    spirv-tools
    spirv-headers
  ];

  nativeCheckInputs = [
    ctestCheckHook
  ];

  checkInputs = [
    gtest
  ];

  strictDeps = true;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeBool "BUILD_EXTERNAL" false)
    (lib.cmakeBool "ALLOW_EXTERNAL_SPIRV_TOOLS" true)
    (lib.cmakeBool "ALLOW_EXTERNAL_GTEST" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  disabledTests =
    # CompileToAstTest.FromFile/array_frag looks for result of UB, expected output is LE
    # https://github.com/KhronosGroup/glslang/issues/2797
    # GlslNonSemanticShaderDebugInfoSpirv13Test.FromFile/spv_debuginfo_coopmatKHR_comp has endianness-issues
    # https://github.com/KhronosGroup/glslang/issues/4145
    lib.optionals (!stdenv.hostPlatform.isLittleEndian) [
      "glslang-gtests"
    ];

  postInstall = ''
    # add a symlink for backwards compatibility
    ln -s $bin/bin/glslang $bin/bin/glslangValidator
  '';

  passthru = lib.optionalAttrs config.allowAliases {
    # Added 2026-01-06, https://github.com/NixOS/nixpkgs/pull/477412
    spirv-tools = throw "'glslang' no longer pins to specific 'spirv-tools'";

    # Added 2026-01-06, https://github.com/NixOS/nixpkgs/pull/477412
    spirv-headers = throw "'glslang' no longer pins to specific 'spirv-headers'";
    tests.cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    changelog = "https://github.com/KhronosGroup/glslang/blob/${finalAttrs.src.tag}/CHANGES.md";
    description = "Khronos reference front-end for GLSL and ESSL";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.ralith ];
    cmakeConfigModules = [ "glslang" ];
  };
})
