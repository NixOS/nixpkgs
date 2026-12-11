{
  lib,
  mkKdeDerivation,
  fetchurl,
  pkg-config,
  ffmpeg,
  kissfftFloat,
  libcdio,
  libpulseaudio,
  pipewire,
  sdl3,
}:
mkKdeDerivation rec {
  pname = "dragon-media-backend";
  version = "0.90.1";

  src = fetchurl {
    url = "mirror://kde/unstable/dragon-media-backend/dragon-media-backend-${version}.tar.xz";
    hash = "sha256-rM7IOynQpVz09w3hvDKz19h2/nbAM/2pSjdukYHC2aM=";
  };

  extraNativeBuildInputs = [
    pkg-config
  ];

  extraBuildInputs = [
    ffmpeg
    kissfftFloat
    libcdio
    libpulseaudio
    pipewire
    sdl3
  ];

  meta.license = with lib.licenses; [
    bsd3
    cc-by-40
    cc-by-sa-40
    cc0
    lgpl21Only
    lgpl3Only
    mit
  ];
}
