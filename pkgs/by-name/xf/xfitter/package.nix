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

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
