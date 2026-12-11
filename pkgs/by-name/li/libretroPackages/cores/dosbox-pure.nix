{
  lib,
  fetchFromCodeberg,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "dosbox-pure";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-04";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-04";
=======
  version = "0-unstable-2026-12-05";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-05";
=======
  version = "0-unstable-2026-12-04";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromCodeberg {
    owner = "schelling";
    repo = "dosbox-pure";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "50152c7aca3e70b5e891b3ebe036aaa925556a3e";
    hash = "sha256-4DctniDAY+Z2VQmhajkgTR2rE+0NbMcGEqlnVmOGEj8=";
=======
<<<<<<< HEAD
    rev = "50152c7aca3e70b5e891b3ebe036aaa925556a3e";
    hash = "sha256-4DctniDAY+Z2VQmhajkgTR2rE+0NbMcGEqlnVmOGEj8=";
=======
    rev = "34362414999c5cf55e1481d93c3332d460df539d";
    hash = "sha256-JH/WleObiEanxGvP1jp7wgLe01Im1xN/zisEPxWQV54=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "34362414999c5cf55e1481d93c3332d460df539d";
    hash = "sha256-JH/WleObiEanxGvP1jp7wgLe01Im1xN/zisEPxWQV54=";
=======
    rev = "50152c7aca3e70b5e891b3ebe036aaa925556a3e";
    hash = "sha256-4DctniDAY+Z2VQmhajkgTR2rE+0NbMcGEqlnVmOGEj8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  hardeningDisable = [ "format" ];
  makefile = "Makefile";

  meta = {
    description = "Port of DOSBox to libretro aiming for simplicity and ease of use";
    homepage = "https://codeberg.org/schelling/dosbox-pure";
    license = lib.licenses.gpl2Plus;
  };
}
