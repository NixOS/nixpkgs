{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  gfortran,
  mpi,
  mpiCheckPhaseHook,

  # passthru
  conduit,
  python3Packages,
  nix-update-script,

  mpiSupport ? false,
  pythonSupport ? false,
  fortranSupport ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "conduit";
  version = "0.9.10";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "LLNL";
    repo = "conduit";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-2qzrkbYatHM47zu6834y2c/dL5E7K9h1EO1cs+Qx3bQ=";
  };

  patches = lib.optionals pythonSupport [
    ./no-pip-python-modules.patch
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ]
  ++ lib.optionals mpiSupport [
    mpi
  ]
  ++ lib.optionals fortranSupport [
    gfortran
  ]
  ++ lib.optionals pythonSupport [
    python3Packages.python
    python3Packages.numpy
    python3Packages.setuptools
    python3Packages.pythonImportsCheckHook
  ];

  cmakeDir = "../src";

  buildInputs = lib.optionals pythonSupport [
    python3Packages.python
    python3Packages.numpy
  ];

  propagatedBuildInputs =
    lib.optionals mpiSupport [
      mpi
    ]
    ++ lib.optionals pythonSupport [
      (python3Packages.mkPythonMetaPackage {
        inherit (finalAttrs) pname version meta;
        dependencies = [
          python3Packages.numpy
        ]
        ++ lib.optional mpiSupport (python3Packages.mpi4py.override { inherit mpi; });
      })
    ];

  cmakeFlags = [
    # Don't leak kernel version into the build output for reproducibility
    (lib.cmakeFeature "CMAKE_SYSTEM_VERSION" "")
    (lib.cmakeBool "ENABLE_MPI" mpiSupport)
    (lib.cmakeBool "ENABLE_PYTHON" pythonSupport)
    (lib.cmakeBool "ENABLE_FORTRAN" fortranSupport)
  ]
  ++ lib.optionals pythonSupport [
    (lib.cmakeFeature "PYTHON_MODULE_INSTALL_PREFIX" "${placeholder "out"}/${python3Packages.python.sitePackages}")
  ];

  nativeInstallCheckInputs =
    lib.optionals mpiSupport [
      mpiCheckPhaseHook
    ]
    ++ lib.optionals (pythonSupport && mpiSupport) [
      (python3Packages.mpi4py.override { inherit mpi; })
    ];

  pythonImportsCheck = [ "conduit" ];

  installCheckPhase =
    let
      excludedTests =
        lib.optionals stdenv.hostPlatform.isDarwin [
          # SIGTRAP***Exception
          "t_conduit_fixed_size_vector"
        ]
        ++ lib.optionals fortranSupport [
          # Non-target array aliased via C pointer fails under gfortran 16 optimization
          "t_f_conduit_node_int"
        ]
        ++ lib.optionals mpiSupport [
          # conduit_blueprint_mpi_mesh_utils.topdown_17_domain fails with MPI_ERR_TRUNCATE under OpenMPI 5
          "t_blueprint_mpi_mesh_tiled"
        ];

      excludedTestsString = lib.optionalString (
        excludedTests != [ ]
      ) "-E '^(${builtins.concatStringsSep "|" excludedTests})$'";
    in
    ''
      runHook preInstallCheck

      ctest --output-on-failure ${excludedTestsString}

      runHook postInstallCheck
    '';
  doInstallCheck = true;

  passthru = {
    tests = {
      withMpi = conduit.override { mpiSupport = true; };
      withPython = conduit.override { pythonSupport = true; };
      withFortran = conduit.override { fortranSupport = true; };
      pythonModule = python3Packages.conduit;
      pythonModuleWithMpi = python3Packages.conduit-mpi;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Simplified Data Exchange for HPC Simulations";
    homepage = "https://github.com/LLNL/conduit";
    changelog = "https://github.com/LLNL/conduit/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3Lbnl;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = lib.platforms.all;
  };
})
