{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "theodore";
  version = "0-unstable-2026-12-29";

  src = fetchFromGitHub {
    owner = "Zlika";
    repo = "theodore";
    rev = "68206f580cf64ae22c271f0aed76b79d009b6473";
    hash = "sha256-3UXNOtXz9dQO1McdaIGJJd9xdPVXJ+2Il9NEdx5FwRc=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";

  meta = {
    description = "Thomson MO/TO emulator core for libretro";
    homepage = "https://github.com/Zlika/theodore";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
}
