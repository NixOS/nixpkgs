{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  vapoursynth,
  nasm,
  fftwFloat,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vapoursynth-mvtools";
  version = "24";

  src = fetchFromGitHub {
    owner = "dubhatervapoursynth";
    repo = "vapoursynth-mvtools";
    rev = "v${finalAttrs.version}";
    hash = "sha256-bEifU1PPNOBr6o9D6DGIzTaG4xjygBxkQYnZxd/4SwQ=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    nasm
  ];
  buildInputs = [
    vapoursynth
    fftwFloat
  ];

  configureFlags = [ "--libdir=$(out)/lib/vapoursynth" ];

  meta = {
    description = "Set of filters for motion estimation and compensation";
    homepage = "https://github.com/dubhatervapoursynth/vapoursynth-mvtools";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ rnhmjoj ];
  };
})
