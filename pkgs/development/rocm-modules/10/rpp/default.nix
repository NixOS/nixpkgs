{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  rocm-cmake,
  rocm-docs-core,
  half,
  clr,
  openmp,
  boost,
  gfortran,
  python3Packages,
  buildDocs ? false, # Needs internet
  useCPU ? false,
  gpuTargets ? clr.localGpuTargets or [ ],
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rpp-${if useCPU then "cpu" else "hip"}${clr.gpuArchSuffix}";

  version = "10.0";

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rocm-libraries";
    tag = "therock-${finalAttrs.version}";
    sparseCheckout = [
      "projects/rpp"
      "shared"
    ];
    hash = "sha256-IMZs/Llv2WBTP4CbWMhJTgTdTAG8orzjg5TjRDJNh4s=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/rpp";

  patches = lib.optionals useCPU [
    # can be removed when upgrading past this PR
    # https://github.com/ROCm/rocm-libraries/pull/10042
    ./fix-imports-cpu.patch
  ];

  nativeBuildInputs = [
    cmake
    rocm-cmake
    clr
    gfortran
  ]
  ++ lib.optionals buildDocs [
    rocm-docs-core
    python3Packages.python
  ];

  buildInputs = [
    half
    openmp
    boost
  ];

  cmakeFlags = [
    "-DROCM_PATH=${clr}"
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
    "-DBACKEND=${if useCPU then "CPU" else "HIP"}"
  ]
  ++ lib.optionals (gpuTargets != [ ]) [
    "-DGPU_TARGETS=${lib.concatStringsSep ";" gpuTargets}"
  ];

  # fixes error: 'posix_memalign' is missing exception specification 'noexcept(true)'
  # during the CPU build. Likely due to rpp adding `-fopenmp` when building without HIP
  env = lib.optionalAttrs useCPU {
    CXXFLAGS = "-isystem ${stdenv.cc}/include";
  };

  postBuild = lib.optionalString buildDocs ''
    python3 -m sphinx -T -E -b html -d _build/doctrees -D language=en ../docs _build/html
  '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };

  meta = {
    description = "Comprehensive high-performance computer vision library for AMD processors";
    homepage = "https://github.com/ROCm/rpp";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
