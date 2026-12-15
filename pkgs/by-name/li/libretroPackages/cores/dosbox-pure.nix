{
  lib,
  fetchFromCodeberg,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "dosbox-pure";
  version = "0-unstable-2026-12-05";

  src = fetchFromCodeberg {
    owner = "schelling";
    repo = "dosbox-pure";
    rev = "34362414999c5cf55e1481d93c3332d460df539d";
    hash = "sha256-JH/WleObiEanxGvP1jp7wgLe01Im1xN/zisEPxWQV54=";
  };

  hardeningDisable = [ "format" ];
  makefile = "Makefile";

  meta = {
    description = "Port of DOSBox to libretro aiming for simplicity and ease of use";
    homepage = "https://codeberg.org/schelling/dosbox-pure";
    license = lib.licenses.gpl2Plus;
  };
}
