{
  lib,
  stdenv,
  fetchFromGitLab,
  apfel,
  apfelgrid,
  applgrid,
  blas,
  ceres-solver,
  cmake,
  gfortran,
  gsl,
  lapack,
  lhapdf,
  libtirpc,
  libyaml,
  yaml-cpp,
  pkg-config,
  qcdnum,
  root,
  zlib,
}:

stdenv.mkDerivation {
  pname = "xfitter";
  version = "2.2.0";

  src = fetchFromGitLab {
    owner = "fitters";
    repo = "xfitter";
    tag = "2.2.0_Future_Freeze";
    domain = "gitlab.cern.ch";
    hash = "sha256-wanxgldvBEuAEOeVok3XgRVStcn9APd+Nj7vpRZUtGs=";
  };

  patches = [
    # Avoid need for -fallow-argument-mismatch
    ./0001-src-GetChisquare.f-use-correct-types-in-calls-to-DSY.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    gfortran
    pkg-config
  ];
  buildInputs = [
    apfel
    apfelgrid
    applgrid
    blas
    ceres-solver
    lhapdf
    lapack
    libyaml
    root
    qcdnum
    gsl
    yaml-cpp
    zlib
  ]
  ++ lib.optional (stdenv.hostPlatform.libc == "glibc") libtirpc;

  # Bundled find modules look for these with find_program
  cmakeFlags = [
    "-Dgsl-config=${lib.getExe' (lib.getDev gsl) "gsl-config"}"
    "-Dqcdnum-config=${lib.getExe' qcdnum "qcdnum-config"}"
    "-Dlhapdf-config=${lib.getExe' lhapdf "lhapdf-config"}"
    "-Dapplgrid-config=${lib.getExe' applgrid "applgrid-config"}"
    "-Dapfelgrid-config=${lib.getExe' apfelgrid "apfelgrid-config"}"
    "-Dapfel-config=${lib.getExe' apfel "apfel-config"}"
    "-Droot-config=${lib.getExe' root "root-config"}"
  ];

  preConfigure = ''
    substituteInPlace "CMakeLists.txt" \
      --replace-fail 'cmake_minimum_required(VERSION 2.8.12.2)' \
                     'cmake_minimum_required(VERSION 3.10)'
  '';

  env = lib.optionalAttrs (stdenv.hostPlatform.libc == "glibc") {
    NIX_CFLAGS_COMPILE = "-I${libtirpc.dev}/include/tirpc";
    NIX_LDFLAGS = "-ltirpc";
  };

  hardeningDisable = [ "format" ];

  # workaround wrong library IDs
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    ln -sv "$out/lib/xfitter/"* "$out/lib/"
  '';

  meta = {
    description = "Open source QCD fit framework designed to extract PDFs and assess the impact of new data";
    license = lib.licenses.gpl3;
    homepage = "https://gitlab.cern.ch/fitters/xfitter";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ veprbl ];
  };
}
