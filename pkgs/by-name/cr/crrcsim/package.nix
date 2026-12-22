{
  lib,
  stdenv,
  fetchurl,
  libGLU,
  libGL,
  SDL,
  SDL_mixer,
  plib,
  libjpeg,
}:
let
  version = "0.9.13";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "crrcsim";
  inherit version;

  src = fetchurl {
    url = "mirror://sourceforge/crrcsim/crrcsim-${finalAttrs.version}.tar.gz";
    sha256 = "abe59b35ebb4322f3c48e6aca57dbf27074282d4928d66c0caa40d7a97391698";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    libGLU
    libGL
    SDL
    SDL_mixer
    plib
    libjpeg
  ];

  configureFlags = [
    "SDL_CONFIG=${lib.getExe' (lib.getDev SDL) "sdl-config"}"
  ];

  patches = [
    ./gcc6.patch
  ];

  meta = {
    description = "Model-airplane flight simulator";
    mainProgram = "crrcsim";
    maintainers = with lib.maintainers; [ raskin ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
    license = lib.licenses.gpl2Only;
  };
})
