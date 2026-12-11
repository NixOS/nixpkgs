{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # docs
  doxygen,
  graphviz,
  ghostscript,
  pdf2svg,
  pkg-config,
  texliveBasic,
  writableTmpDirAsHomeHook,

  # tests
  catch2_3,
  cppad,
  gmp,
  llvmPackages,
  matio,
  mpfr,
  python3Packages,
  simde,
  suitesparse,
}:

let
  doxygenTexlive = texliveBasic.withPackages (ps: [
    ps.newunicodechar
    ps.stmaryrd
    ps.xcolor
  ]);
in

stdenv.mkDerivation (finalAttrs: {
  pname = "jrl-cmakemodules";
  version = "2.4.0";

  __structuredAttrs = true;
<<<<<<< HEAD
<<<<<<< HEAD
  srictDeps = true;
=======
<<<<<<< HEAD
  srictDeps = true;
=======
  strictDeps = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
=======
  srictDeps = true;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "jrl-umi3218";
    repo = "jrl-cmakemodules";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PX4umhwIXEJqFbvhYZM1WqiPqZ8RJgvFvtroxGDg9mU=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  buildInputs = [ bashNonInteractive ];

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  buildInputs = [ bashNonInteractive ];

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "JRL_CMAKEMODULES_GENERATE_API_DOC" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_CPPAD" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_CPPADCG" false) # wait for #390728
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_GMP" true)
    (lib.cmakeBool "JRL_CMAKEMODULES_ENABLE_TEST_MPFR" true)
  ];

  doCheck = true;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  nativeCheckInputs = [ python3Packages.pytest ];

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  nativeCheckInputs = [ python3Packages.pytest ];

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  checkInputs = [
    catch2_3
    cppad
    gmp
    matio
    mpfr
    python3Packages.boost
    python3Packages.nanobind
    python3Packages.numpy
<<<<<<< HEAD
<<<<<<< HEAD
    python3Packages.pytest
=======
<<<<<<< HEAD
    python3Packages.pytest
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    python3Packages.pytest
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    simde
    suitesparse
  ]
  ++ lib.optionals stdenv.cc.isClang [
    # Otherwise `FindCHOLMOD` fails
    # Could NOT find OpenMP_C (missing: OpenMP_C_FLAGS OpenMP_C_LIB_NAMES)
    llvmPackages.openmp
  ];

  passthru = {
    updateScript = nix-update-script { };
    docsNativeBuildInputs = [
      cmake
      doxygen
      doxygenTexlive
      graphviz
      ghostscript
      pdf2svg
      pkg-config
      writableTmpDirAsHomeHook
    ];
    docsCmakeFlags = [
      (lib.cmakeFeature "DOXYGEN_FORMULA_FONTSIZE" "13")
      (lib.cmakeFeature "DOXYGEN_HTML_FORMULA_FORMAT" "svg")
      (lib.cmakeFeature "DOXYGEN_HTML_OUTPUT" "doxygen-html")
      (lib.cmakeBool "DOXYGEN_USE_MATHJAX" false)
      (lib.cmakeBool "BUILD_DOCUMENTATION" true)
      (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
    ];
  };

  meta = {
    description = "CMake utility toolbox";
    homepage = "https://github.com/jrl-umi3218/jrl-cmakemodules";
    changelog = "https://github.com/jrl-umi3218/jrl-cmakemodules/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.nim65s ];
    platforms = lib.platforms.all;
  };
})
