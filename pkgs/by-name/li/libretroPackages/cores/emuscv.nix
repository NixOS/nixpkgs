{
  lib,
  fetchFromGitLab,
  mkLibretroCore,
  stdenv,
}:
mkLibretroCore {
  core = "emuscv";
  version = "0-unstable-2026-10-14";

  src = fetchFromGitLab {
    owner = "MaaaX-EPOCH84";
    repo = "libretro-emuscv";
    rev = "33900ce24f45c429b533fdae7844e04d64a9a1b9";
    hash = "sha256-TuhEeKAKZym4bUlKfhWCdZIqdOrynd3eut1qcTaBgvk=";
  };

  # Uses gcc by default, which doesn't link libstdc++
  makeFlags = [ "CXX=${stdenv.cc.targetPrefix}c++" ];

  meta = {
    description = "Epoch/Yeno Super Cassette Vision emulator core for libretro";
    homepage = "https://gitlab.com/MaaaX-EPOCH84/libretro-emuscv";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
}
