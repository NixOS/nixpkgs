{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  texinfo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libbinio";
  version = "1.5-unstable-2026-07-26";

  src = fetchFromGitHub {
    owner = "adplug";
    repo = "libbinio";
    rev = "3baed731da6b44883c6820132fb1d2a44abc0939";
    hash = "sha256-3qIw1wueRqNVdC8BFnlyYCoDs39L+Phdy9JX68FD1Tc=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    texinfo
  ];

  outputs = [
    "out"
    "dev"
    "info"
  ];

  enableParallelBuilding = true;

  meta = {
    description = "Platform-independent way to access binary data streams in C++";
    homepage = "https://github.com/adplug/libbinio";
    mainProgram = "libbinio";
    platforms = lib.platforms.unix;
    license = with lib.licenses; [ lgpl21Plus ];
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
