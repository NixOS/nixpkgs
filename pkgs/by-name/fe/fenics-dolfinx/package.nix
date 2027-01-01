{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  spdlog,
  pugixml,
  boost,
  petsc,
  slepc,
  kahip,
  adios2,
  fenics-basix,
  fenics-ffcx,
  catch2_3,
  testers,
  python3Packages,
  withParmetis ? false,
}:
let
  dolfinxPackages = petsc.petscPackages.overrideScope (
    final: prev: {
      slepc = final.callPackage slepc.override { };
      adios2 = final.callPackage adios2.override { };
      kahip = final.callPackage kahip.override { };
    }
  );
in
stdenv.mkDerivation (finalAttrs: {
  version = "0.12.0";
  pname = "fenics-dolfinx";

  src = fetchFromGitHub {
    owner = "fenics";
    repo = "dolfinx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sjC7JCLwI4iIbanlGU/DZpO1fDDdx9YZTBm0i+Hw9kU=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    dolfinxPackages.mpi
  ];

  buildInputs = [
    dolfinxPackages.kahip
    dolfinxPackages.scotch
  ]
  ++ lib.optional withParmetis dolfinxPackages.parmetis;

  propagatedBuildInputs = [
    spdlog
    pugixml
    boost
    petsc
    dolfinxPackages.hdf5
    dolfinxPackages.slepc
    dolfinxPackages.adios2
    fenics-basix
    fenics-ffcx
  ];

  cmakeDir = "../cpp";

  cmakeFlags = [
    (lib.cmakeFeature "DOLFINX_ENABLE_ADIOS2" "ON")
    # Find the installed C++ Basix instead of the Python module's directory.
    (lib.cmakeBool "DOLFINX_BASIX_PYTHON" false)
    (lib.cmakeBool "DOLFINX_UFCX_PYTHON" false)
    (lib.cmakeFeature "DOLFINX_ENABLE_HDF5" "ON")
    (lib.cmakeFeature "DOLFINX_ENABLE_PETSC" "ON")
    (lib.cmakeFeature "DOLFINX_ENABLE_PARMETIS" (if withParmetis then "ON" else "OFF"))
    (lib.cmakeFeature "DOLFINX_ENABLE_SCOTCH" "ON")
    (lib.cmakeFeature "DOLFINX_ENABLE_SLEPC" "ON")
    (lib.cmakeFeature "DOLFINX_ENABLE_KAHIP" "ON")
    # FindSuperLU_DIST requires SuperLU_DIST >= 9.4.0 built with HAVE_PARMETIS (unfree)
    (lib.cmakeFeature "DOLFINX_ENABLE_SUPERLU_DIST" "OFF")
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ];

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    unittests = stdenv.mkDerivation {
      pname = "${finalAttrs.pname}-unittests";
      inherit (finalAttrs) version src;

      cmakeDir = "../cpp/test";

      nativeBuildInputs = [
        cmake
        pkg-config
        # The C++ FFCx package installs ufcx headers; form compilation needs the ffcx CLI.
        python3Packages.fenics-ffcx
      ];

      buildInputs = [ finalAttrs.finalPackage ];

      nativeCheckInputs = [ catch2_3 ];

      doCheck = true;

      installPhase = ''
        touch $out
      '';
    };
  };

  meta = {
    homepage = "https://fenicsproject.org";
    downloadPage = "https://github.com/fenics/dolfinx";
    description = "Computational environment of FEniCSx and implements the FEniCS Problem Solving Environment in C++ and Python";
    changelog = "https://github.com/fenics/dolfinx/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      bsd2
      lgpl3Plus
    ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "dolfinx" ];
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
