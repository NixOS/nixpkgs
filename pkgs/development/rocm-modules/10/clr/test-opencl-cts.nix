{
  lib,
  makeImpureTest,
  opencl-cts,
  clr,
  fetchFromGitHub,
}:

makeImpureTest {
  name = "opencl-cts";
  testedPackage = "rocmPackages.clr";

  sandboxPaths = [
    "/sys"
    "/dev/dri"
    "/dev/kfd"
  ];

  nativeBuildInputs = [
    opencl-cts.overrideAttrs
    (old: rec {
      version = "2026-10-21-00";

      src = fetchFromGitHub {
        owner = "KhronosGroup";
        repo = "OpenCL-CTS";
        rev = "v${version}";
        hash = "sha256-wFsmS+PxQJMZxqKGUUU0ZatLH6WAv/h0zeovMUiTjtM=";
      };
    })
  ];
  OCL_ICD_VENDORS = "${clr.icd}/etc/OpenCL/vendors";

  testScript = ''
    test_basic arraycopy arrayreadwrite astype barrier vector_swizzle work_item_functions
  '';

  meta = {
    teams = [ lib.teams.rocm ];
  };
}
