{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "spirv-headers";
  version = "1.4.370.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "SPIRV-Headers";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-AH5QBePLpAaGarK1U8asI/MNkiNeNeJLb+0SEQVGvmE=";
  };

  nativeBuildInputs = [ cmake ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Machine-readable components of the Khronos SPIR-V Registry";
    homepage = "https://github.com/KhronosGroup/SPIRV-Headers";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.ralith ];
    pkgConfigModules = [ "SPIRV-Headers" ];
    cmakeConfigModules = [ "SPIRV-Headers" ];
  };
})
