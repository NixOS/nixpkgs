{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "fbneo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
  version = "0-unstable-2026-12-11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-11";
=======
  version = "0-unstable-2026-11-30";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "fbneo";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "20acf9f515c7e3f6efa48c10b5dd5b180db709af";
    hash = "sha256-XLtRSGqkHddIA5hPeOGbeBtGW+wqpnTLyypUon0pbQc=";
=======
<<<<<<< HEAD
    rev = "20acf9f515c7e3f6efa48c10b5dd5b180db709af";
    hash = "sha256-XLtRSGqkHddIA5hPeOGbeBtGW+wqpnTLyypUon0pbQc=";
=======
    rev = "9ca62cec02f6b9a59213bfb510ab42951c1d27a3";
    hash = "sha256-5jLHG5EBTW21b5vK0Q+NwKyXLIXS09OyfvJ8C2b/CeI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "9ca62cec02f6b9a59213bfb510ab42951c1d27a3";
    hash = "sha256-5jLHG5EBTW21b5vK0Q+NwKyXLIXS09OyfvJ8C2b/CeI=";
=======
    rev = "20acf9f515c7e3f6efa48c10b5dd5b180db709af";
    hash = "sha256-XLtRSGqkHddIA5hPeOGbeBtGW+wqpnTLyypUon0pbQc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  makefile = "Makefile";
  preBuild = "cd src/burner/libretro";

  meta = {
    description = "Port of FBNeo to libretro";
    homepage = "https://github.com/libretro/fbneo";
    license = lib.licenses.unfreeRedistributable;
  };
}
