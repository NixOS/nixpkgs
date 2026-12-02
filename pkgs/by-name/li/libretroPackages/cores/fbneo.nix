{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "fbneo";
  version = "0-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "fbneo";
    rev = "20acf9f515c7e3f6efa48c10b5dd5b180db709af";
    hash = "sha256-XLtRSGqkHddIA5hPeOGbeBtGW+wqpnTLyypUon0pbQc=";
  };

  makefile = "Makefile";
  preBuild = "cd src/burner/libretro";

  meta = {
    description = "Port of FBNeo to libretro";
    homepage = "https://github.com/libretro/fbneo";
    license = lib.licenses.unfreeRedistributable;
  };
}
