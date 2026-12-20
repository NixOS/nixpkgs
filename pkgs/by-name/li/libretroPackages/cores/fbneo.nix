{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "fbneo";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "fbneo";
    rev = "9ca62cec02f6b9a59213bfb510ab42951c1d27a3";
    hash = "sha256-5jLHG5EBTW21b5vK0Q+NwKyXLIXS09OyfvJ8C2b/CeI=";
  };

  makefile = "Makefile";
  preBuild = "cd src/burner/libretro";

  meta = {
    description = "Port of FBNeo to libretro";
    homepage = "https://github.com/libretro/fbneo";
    license = lib.licenses.unfreeRedistributable;
  };
}
