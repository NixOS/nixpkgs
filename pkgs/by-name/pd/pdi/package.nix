{
  lib,
  stdenv,
  fetchFromGitHub,

  # nativeBuildInputs
  python3,
  cmake,
  gfortran,
  pkg-config,
  hdf5-mpi,
  zpp,

  # buildInputs
  gbenchmark,
  libyaml,
  mpi,
  netcdf,
  spdlog,

  # passthru
  nix-update-script,
  testers,
  pdi,
}:
let
  python = python3.withPackages (
    p: with p; [
      distutils
      setuptools
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pdi";
  version = "1.13.0";

  src = fetchFromGitHub {
    owner = "pdidev";
    repo = "pdi";
    tag = finalAttrs.version;
    hash = "sha256-JE2v1ymdiDEQQUrRXV/nciuld9iWA8lOM5NKuCyJdXg=";
  };

  nativeBuildInputs = [
    cmake
    gfortran
    pkg-config
    python
    hdf5-mpi
    zpp
  ];

  buildInputs = [
    gbenchmark
    hdf5-mpi
    libyaml
    mpi
    netcdf
    spdlog
  ];

  cmakeFlags = [
    # Force using nix gbenchmark instead of vendored version
    (lib.cmakeFeature "USE_benchmark" "SYSTEM")
    (lib.cmakeBool "BUILD_NETCDF_PARALLEL" false)
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = pdi;
      command = "pdirun";
    };
  };

  meta = {
    description = "Library that aims todecouple high-performance simulation codes from I/O concerns";
    homepage = "https://pdi.dev/master/";
    changelog = "https://github.com/pdidev/pdi/releases/tag/${finalAttrs.version}";
    license = lib.licenses.bsd3;
    mainProgram = "pdirun";
    maintainers = with lib.maintainers; [ GaetanLepage ];
    badPlatforms = [
      # fatal error: 'link.h' file not found
      lib.systems.inspect.patterns.isDarwin
    ];
  };
})
