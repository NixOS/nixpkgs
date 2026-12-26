{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gcc,
  gcc-unwrapped,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "6.0.1";
  pname = "messer-slim";

  src = fetchFromGitHub {
    owner = "MesserLab";
    repo = "SLiM";
    rev = "v${finalAttrs.version}";
    hash = "sha256-sGxmquhm4aDaf/v6pVK8RWtdir+o+MTTtVDt56gfZIc=";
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
