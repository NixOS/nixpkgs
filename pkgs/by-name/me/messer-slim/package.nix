{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gcc,
  gcc-unwrapped,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "6.0";
  pname = "messer-slim";

  src = fetchFromGitHub {
    owner = "MesserLab";
    repo = "SLiM";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zhdKk2SEaNkmLQ5m3ZsCnorcaAD+EEn1fXwuRjdAXYA=";
  };

  nativeBuildInputs = [
    cmake
    gcc
    gcc-unwrapped
  ];

  cmakeFlags = [
    "-DCMAKE_AR=${gcc-unwrapped}/bin/gcc-ar"
    "-DCMAKE_RANLIB=${gcc-unwrapped}/bin/gcc-ranlib"
  ];

  meta = {
    description = "Evolutionary simulation framework";
    homepage = "https://messerlab.org/slim/";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ bzizou ];
    platforms = lib.platforms.all;
  };
})
