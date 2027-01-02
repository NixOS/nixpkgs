{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "bsnes";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "bsnes-libretro";
    rev = "f9344df74b3a6de49996cd4841038443ef595502";
    hash = "sha256-CKsTB8VWkhob/Ne3eOcQjyqPPcnZbZEDM1c9+dpFdsE=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail '-mmacosx-version-min=10.1' ""
  '';

  makefile = "Makefile";

  meta = {
    description = "Port of bsnes to libretro";
    homepage = "https://github.com/libretro/bsnes-libretro";
    license = lib.licenses.gpl3Only;
  };
}
