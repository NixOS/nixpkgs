{
  lib,
  stdenv,
  fetchFromCodeberg,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "dosbox-pure";
  version = "0-unstable-2026-12-18";

  src = fetchFromCodeberg {
    owner = "schelling";
    repo = "dosbox-pure";
    rev = "9f829672c0260b2cf0171a2fd2a297ae85a7dc51";
    hash = "sha256-T4L9zVlcFfteSLBrYQm2rvI+j0knmRLGCKKUNHUIsjo=";
  };

  hardeningDisable = [ "format" ];
  makefile = "Makefile";
  # Detected by looking for /Applications, which the sandbox hides
  makeFlags = lib.optionals stdenv.hostPlatform.isDarwin [ "ISMAC=1" ];

  meta = {
    description = "Port of DOSBox to libretro aiming for simplicity and ease of use";
    homepage = "https://codeberg.org/schelling/dosbox-pure";
    license = lib.licenses.gpl2Plus;
  };
}
