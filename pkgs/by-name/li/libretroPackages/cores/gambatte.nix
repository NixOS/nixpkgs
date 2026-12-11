{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "gambatte";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-27";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-27";
=======
  version = "0-unstable-2026-12-15";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-15";
=======
  version = "0-unstable-2026-11-27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "gambatte-libretro";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "b14881d382d251c75dcf465ccc9e0f1e1bb39ca9";
    hash = "sha256-Yv6mnNRooUbvj48AoOEA5hHkossgWiDLhbQKCko28AY=";
=======
<<<<<<< HEAD
    rev = "b14881d382d251c75dcf465ccc9e0f1e1bb39ca9";
    hash = "sha256-Yv6mnNRooUbvj48AoOEA5hHkossgWiDLhbQKCko28AY=";
=======
    rev = "c29be25df4e65241cb91830f138e2ef93a4cbdbd";
    hash = "sha256-Q6Gaj9KsAs2CKGozUOyvAx3JraN59lyEVnbmQzbBo3Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "c29be25df4e65241cb91830f138e2ef93a4cbdbd";
    hash = "sha256-Q6Gaj9KsAs2CKGozUOyvAx3JraN59lyEVnbmQzbBo3Q=";
=======
    rev = "b14881d382d251c75dcf465ccc9e0f1e1bb39ca9";
    hash = "sha256-Yv6mnNRooUbvj48AoOEA5hHkossgWiDLhbQKCko28AY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Gambatte libretro port";
    homepage = "https://github.com/libretro/gambatte-libretro";
    license = lib.licenses.gpl2Only;
  };
}
