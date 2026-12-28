{
  lib,
  stdenv,

  fetchFromGitHub,

  cmake,
  blasfeo,
  llvmPackages,
  gtest,
  ctestCheckHook,
  testers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fatrop";
  version = "1.2.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "meco-group";
    repo = "fatrop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xSF+rbr8jeWdoPxgr0y6glwSHhquKlUk0T7Yd//0Ar0=";
  };

  nativeBuildInputs = [ cmake ];
  propagatedBuildInputs = [
    blasfeo
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ llvmPackages.openmp ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_WITH_BLASFEO" false)
  ];

  doCheck = true;

  nativeCheckInputs = [ ctestCheckHook ];
  checkInputs = [ gtest ];

  disabledTests = lib.optionals stdenv.hostPlatform.isDarwin [
    "LUFactorizationTest.transposedLUFactorization"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "Nonlinear optimal control problem solver that aims to be fast, support a broad class of optimal control problems and achieve a high numerical robustness";
    homepage = "https://github.com/meco-group/fatrop";
    license = with lib.licenses; [
      bsd2
      epl20
    ];
    maintainers = with lib.maintainers; [ nim65s ];
    cmakeConfigModules = [ "fatrop" ];
    platforms = lib.platforms.unix ++ lib.platforms.windows;
  };
})
