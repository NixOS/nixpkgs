{
  lib,
  fetchFromGitHub,
  stdenv,

  cmake,
  jrl-cmakemodules,
  pinocchio,
  python3Packages,
  pythonSupport ? false,

  withDoc ? stdenv.hostPlatform == stdenv.buildPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ndcurves";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "loco-3d";
    repo = "ndcurves";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X9p01hMoAx6fMSEU/nf/eqyFgy23mZrpBFonjoT1DLo=";
  };

  outputs = [
    "out"
  ]
  ++ lib.optional withDoc "doc";

  strictDeps = true;

  buildInputs = [ jrl-cmakemodules ];
  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsNativeBuildInputs
  ++ lib.optionals pythonSupport [
    python3Packages.python
    python3Packages.pythonImportsCheckHook
  ];
  propagatedBuildInputs =
    lib.optionals pythonSupport [
      python3Packages.eigenpy
      python3Packages.pinocchio
    ]
    ++ lib.optional (!pythonSupport) pinocchio;

  cmakeFlags = [
    (lib.cmakeBool "BUILD_PYTHON_INTERFACE" pythonSupport)
    (lib.cmakeBool "CURVES_WITH_PINOCCHIO_SUPPORT" true)
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsCmakeFlags
  ++ lib.optional stdenv.hostPlatform.isAarch64 (
    lib.cmakeFeature "CMAKE_CTEST_ARGUMENTS" "--exclude-regex;'curves_tests|python-curves'"
  );

  doCheck = true;

  pythonImportsCheck = [ "ndcurves" ];

  meta = {
    description = "Library for creating smooth cubic splines";
    homepage = "https://github.com/loco-3d/ndcurves";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.nim65s ];
    platforms = lib.platforms.unix;
  };
})
