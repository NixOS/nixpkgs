{
  lib,
  fetchFromCodeberg,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "dosbox-pure";
  version = "0-unstable-2026-12-04";

  src = fetchFromCodeberg {
    owner = "schelling";
    repo = "dosbox-pure";
    rev = "50152c7aca3e70b5e891b3ebe036aaa925556a3e";
    hash = "sha256-4DctniDAY+Z2VQmhajkgTR2rE+0NbMcGEqlnVmOGEj8=";
  };

  hardeningDisable = [ "format" ];
  makefile = "Makefile";

  meta = {
    description = "Port of DOSBox to libretro aiming for simplicity and ease of use";
    homepage = "https://codeberg.org/schelling/dosbox-pure";
    license = lib.licenses.gpl2Plus;
  };
}
