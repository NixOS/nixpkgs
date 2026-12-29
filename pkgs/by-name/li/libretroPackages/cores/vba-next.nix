{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "vba-next";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "vba-next";
    rev = "0f27650e0fbd89384053528a53a20bb39691c75d";
    hash = "sha256-lBsN7fYpFnzLyTKjYqdTMVMnETlddSzcWj2JPs0Of24=";
  };

  meta = {
    description = "VBA-M libretro port with modifications for speed";
    homepage = "https://github.com/libretro/vba-next";
    license = lib.licenses.gpl2Only;
  };
}
