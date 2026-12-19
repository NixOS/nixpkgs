{
  lib,
  makeImpureTest,
  rocm-smi,
  rocwmma,
}:

makeImpureTest {
  name = "gemm-validate";
  testedPackage = "rocmPackages_10.rocwmma";

  sandboxPaths = [
    "/sys"
    "/dev/dri"
    "/dev/kfd"
  ];

  nativeBuildInputs = [
    rocm-smi
    rocwmma.test
  ];

  testScript = ''
    rocm-smi

    # run single test from the suite to check end to end works
    ${rocwmma.test}/bin/gemm_PGR1_LB2_MP0_MB_CP_BLK-validate \
      --gtest_filter='Gemm_PGR1_LB2_MP0_MB_CP/BLK_16x16_NN_1x1.RunKernel/0'
  '';

  meta = {
    teams = [ lib.teams.rocm ];
  };
}
