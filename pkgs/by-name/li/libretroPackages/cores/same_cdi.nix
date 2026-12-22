{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "same_cdi";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "same_cdi";
    rev = "5c1e80d85b26d0ef91ab279a290a5dd07a2dc0ef";
    hash = "sha256-d/xsXZacHBgt7BPmvgVJefmM3LTxk1EhFHEk1bNxoMU=";
  };

  meta = {
    description = "SAME_CDI is a libretro core to play CD-i games";
    homepage = "https://github.com/libretro/same_cdi";
    license = with lib.licenses; [
      bsd3
      gpl2Plus
    ];
  };
}
