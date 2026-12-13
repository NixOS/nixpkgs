{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "vba-next";
  version = "0-unstable-2026-11-26";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "vba-next";
    rev = "3368846492beb2632d8d6b013582abb3b720689e";
    hash = "sha256-1DnCOzyutmDQ3NKYwfdqqK7uTFOujpHkgTu94ZkY+tM=";
  };

  meta = {
    description = "VBA-M libretro port with modifications for speed";
    homepage = "https://github.com/libretro/vba-next";
    license = lib.licenses.gpl2Only;
  };
}
