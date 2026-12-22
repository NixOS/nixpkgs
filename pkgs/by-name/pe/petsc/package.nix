{
  lib,
  newScope,
  stdenv,
  fetchzip,
  bash,
  pkg-config,
  gfortran,
  bison,
  mpi, # generic mpi dependency
  mpiCheckPhaseHook,
  python3Packages,

  # Build options
  debug ? false,
  scalarType ? "real",
  precision ? "double",
  mpiSupport ? true,
  fortranSupport ? true,
  pythonSupport ? false, # petsc python binding
  withExamples ? false,
  withFullDeps ? false, # full External libraries support
  withCommonDeps ? true, # common External libraries support

  # External libraries options
  withHdf5 ? withCommonDeps,
  withMetis ? withCommonDeps,
  withZlib ? (withP4est || withPtScotch),
  withScalapack ? withCommonDeps && mpiSupport,
  withParmetis ? withFullDeps, # parmetis is unfree
  withPtScotch ? withCommonDeps && mpiSupport,
  withMumps ? withCommonDeps,
  withP4est ? withFullDeps,
  # hypre in nixpkgs is built for real scalars only
  withHypre ? withCommonDeps && mpiSupport && (scalarType == "real"),
  withFftw ? withCommonDeps,
  withSuperLu ? withCommonDeps,
  withSuperLuDist ? withCommonDeps && mpiSupport,
  withSuitesparse ? withCommonDeps,

  # External libraries
  blas,
  lapack,
  hdf5,
  metis,
  parmetis,
  scotch,
  scalapack,
  mumps,
  p4est,
  zlib, # propagated by p4est but required by petsc
  hypre,
  fftw,
  superlu,
  superlu_dist,
  suitesparse,

  # Used in passthru.tests
  petsc,
  mpich,
}:
assert withFullDeps -> withCommonDeps;

# This version of PETSc does not support a non-MPI p4est build
assert withP4est -> (mpiSupport && withZlib);

# Package parmetis depend on metis and mpi support
assert withParmetis -> (withMetis && mpiSupport);

assert withPtScotch -> (mpiSupport && withZlib);
assert withScalapack -> mpiSupport;
assert (withMumps && mpiSupport) -> withScalapack;
assert withHypre -> (mpiSupport && scalarType == "real");
assert withSuperLuDist -> mpiSupport;

let
  petscPackages = lib.makeScope newScope (self: {
    inherit
      mpi
      python3Packages
      # global override options
      mpiSupport
      fortranSupport
      pythonSupport
      precision
      withPtScotch
      ;
    enableMpi = self.mpiSupport;

    petscPackages = self;
    # external libraries
    blas = self.callPackage blas.override { };
    lapack = self.callPackage lapack.override { };
    hdf5 = self.callPackage hdf5.override {
      inherit gfortran;
      cppSupport = !mpiSupport;
    };
    metis = self.callPackage metis.override { };
    parmetis = self.callPackage parmetis.override { };
    scotch = self.callPackage scotch.override { };
    scalapack = self.callPackage scalapack.override { };
    mumps = self.callPackage mumps.override { };
    p4est = self.callPackage p4est.override { };
    hypre = self.callPackage hypre.override { };
    fftw = self.callPackage fftw.override { };
    superlu = self.callPackage superlu.override { };
    superlu_dist = self.callPackage superlu_dist.override { };
    suitesparse = self.callPackage suitesparse.override { };
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "petsc";
  version = "3.26.2";

  src = fetchzip {
    url = "https://web.cels.anl.gov/projects/petsc/download/release-snapshots/petsc-${finalAttrs.version}.tar.gz";
    hash = "sha256-1hKVA0Sk1jWPTqmMvCEBSghHroYT8kVBeOZMsxB4PCU=";
  };

  postPatch = ''
    patchShebangs ./lib/petsc/bin

    substituteInPlace config/example_template.py \
      --replace-fail "/usr/bin/env bash" "${bash}/bin/bash"

    substituteInPlace config/BuildSystem/config/packages/petsc4py.py \
      --replace-fail "installLibPath = os.path.join(self.installDir, 'lib')" \
      "installLibPath = os.path.join(self.installDir, '${python3Packages.python.sitePackages}')" \
      --replace-fail "self.addDefine('PETSC4PY_INSTALL_PATH','\"'+os.path.join(self.installdir.dir,'lib')+'\"')" \
      "self.addDefine('PETSC4PY_INSTALL_PATH','\"'+installLibPath+'\"')"
  '';

  strictDeps = true;

  nativeBuildInputs = [
    gfortran
    pkg-config
    bison
    python3Packages.python
  ]
  ++ lib.optional mpiSupport mpi
  ++ lib.optionals pythonSupport [
    python3Packages.setuptools
    python3Packages.cython
  ];

  buildInputs = [
    petscPackages.blas
    petscPackages.lapack
  ]
  ++ lib.optional withZlib zlib
  ++ lib.optional withHdf5 petscPackages.hdf5
  ++ lib.optional withP4est petscPackages.p4est
  ++ lib.optional withMetis petscPackages.metis
  ++ lib.optional withParmetis petscPackages.parmetis
  ++ lib.optional withPtScotch petscPackages.scotch
  ++ lib.optional withScalapack petscPackages.scalapack
  ++ lib.optional withMumps petscPackages.mumps
  ++ lib.optional withHypre petscPackages.hypre
  ++ lib.optional withSuperLu petscPackages.superlu
  ++ lib.optional withSuperLuDist petscPackages.superlu_dist
  ++ lib.optional withFftw petscPackages.fftw
  ++ lib.optional withSuitesparse petscPackages.suitesparse;

  propagatedBuildInputs = lib.optional pythonSupport python3Packages.numpy;

  configureFlags = [
    "--with-blaslapack=1"
    "--with-scalar-type=${scalarType}"
    "--with-precision=${precision}"
    "--with-mpi=${if mpiSupport then "1" else "0"}"
  ]
  ++ lib.optionals (!mpiSupport) [
    "--with-cc=${stdenv.cc}/bin/${if stdenv.cc.isGNU then "gcc" else "clang"}"
    "--with-cxx=${stdenv.cc}/bin/${if stdenv.cc.isGNU then "g++" else "clang++"}"
    "--with-fc=${gfortran}/bin/gfortran"
  ]
  ++ lib.optionals mpiSupport [
    "--with-cc=${lib.getDev mpi}/bin/mpicc"
    "--with-cxx=${lib.getDev mpi}/bin/mpicxx"
    "--with-fc=${lib.getDev mpi}/bin/mpif90"
  ]
  ++ lib.optional (!debug) "--with-debugging=0"
  ++ lib.optional (!fortranSupport) "--with-fortran-bindings=0"
  ++ lib.optional pythonSupport "--with-petsc4py=1"
  ++ lib.optional withMetis "--with-metis=1"
  ++ lib.optional withParmetis "--with-parmetis=1"
  ++ lib.optional withPtScotch "--with-ptscotch=1"
  ++ lib.optional withScalapack "--with-scalapack=1"
  ++ lib.optional withMumps "--with-mumps=1"
  ++ lib.optional (withMumps && !mpiSupport) "--with-mumps-serial=1"
  ++ lib.optional withP4est "--with-p4est=1"
  ++ lib.optional withZlib "--with-zlib=1"
  ++ lib.optional withHdf5 "--with-hdf5=1"
  ++ lib.optional withHypre "--with-hypre=1"
  ++ lib.optional withSuperLu "--with-superlu=1"
  ++ lib.optional withSuperLuDist "--with-superlu_dist=1"
  ++ lib.optional withFftw "--with-fftw=1"
  ++ lib.optional withSuitesparse "--with-suitesparse=1";

  installTargets = [ (if withExamples then "install" else "install-lib") ];

  enableParallelBuilding = true;

  # Ensure petscvariables contains absolute paths for compilers and flags so that downstream
  # packages relying on PETSc's runtime configuration (e.g. form compilers, code generators)
  # can correctly compile and link generated code
  postInstall = lib.concatStringsSep "\n" (
    map (
      package:
      let
        pname = package.pname or package.name;
        prefix =
          if (pname == "blas" || pname == "lapack") then
            "BLASLAPACK"
          else
            lib.toUpper (builtins.elemAt (lib.splitString "-" pname) 0);
      in
      ''
        substituteInPlace $out/lib/petsc/conf/petscvariables \
          --replace-fail "${prefix}_INCLUDE =" "${prefix}_INCLUDE = -I${lib.getDev package}/include" \
          --replace-fail "${prefix}_LIB =" "${prefix}_LIB = -L${lib.getLib package}/lib"
      ''
    ) finalAttrs.buildInputs
  );

  __darwinAllowLocalNetworking = true;

  # This is needed as the checks need to compile and link the test cases with
  # -lpetsc, which is not available in the checkPhase, which is executed before
  # the installPhase. The installCheckPhase comes after the installPhase, so
  # the library is installed and available.
  # Sandbox has no GPU
  doInstallCheck = !(mpiSupport && (mpi.rocmSupport or false));
  installCheckTarget = "check_install";
  # check_install is defined in PETSc's top-level makefile. Select it directly
  # instead of the default GNUmakefile wrapper, then check the installed prefix
  # by pointing PETSC_DIR at $out. PETSC_ARCH must be empty for prefix installs,
  # where lib/petsc/conf is not nested below an architecture-specific build dir.
  installCheckFlags = [
    "-f"
    "makefile"
    "PETSC_DIR=${placeholder "out"}"
    "PETSC_ARCH="
  ];

  nativeInstallCheckInputs = [
    mpiCheckPhaseHook
  ]
  ++ lib.optionals pythonSupport [
    python3Packages.pythonImportsCheckHook
    python3Packages.unittestCheckHook
  ];

  unittestFlags = [
    "--start-directory=src/binding/petsc4py/test"
    "-v"
  ];

  pythonImportsCheck = [ "petsc4py" ];

  passthru = {
    inherit
      mpiSupport
      pythonSupport
      fortranSupport
      ;
    petscPackages = petscPackages.overrideScope (
      final: prev: {
        petsc = finalAttrs.finalPackage;
      }
    );
    tests = {
      serial = petsc.override {
        mpiSupport = false;
      };
    }
    // lib.optionalAttrs stdenv.hostPlatform.isLinux {
      fullDeps = petsc.override {
        withFullDeps = true;
        withParmetis = false;
      };
      mpich = petsc.override {
        mpi = mpich;
      };
    };
  };

  setupHook = ./setup-hook.sh;

  __structuredAttrs = true;

  meta = {
    description = "Portable Extensible Toolkit for Scientific computation";
    homepage = "https://petsc.org/release/";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
