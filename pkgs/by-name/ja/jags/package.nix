{
  lib,
  stdenv,
  fetchurl,
  gfortran,
  blas,
  lapack,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "JAGS";
  version = "5.0.3";

  src = fetchurl {
    url = "mirror://sourceforge/mcmc-jags/JAGS-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-AIr270e8DkQH/AOPJfd9y4wvxWH5PNVm8KdBHqtfAKI=";
  };

  nativeBuildInputs = [
    gfortran
    pkg-config
  ];

  buildInputs = [
    blas
    lapack
  ];

  meta = {
    description = "Just Another Gibbs Sampler";
    mainProgram = "jags";
    license = lib.licenses.gpl2;
    homepage = "http://mcmc-jags.sourceforge.net";
    maintainers = [ lib.maintainers.andres ];
    platforms = lib.platforms.unix;
  };
})
