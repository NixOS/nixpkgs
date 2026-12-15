{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  unstableGitUpdater,
}:
mkLibretroCore {
  core = "puae2021";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
    rev = "80a612b323d55d68fac818a5e147606585ea942a";
    hash = "sha256-0GfZ7ZRJWALLwp1GrvGXPGroxAcEqquQbtL7FdndAAg=";
  };

  makefile = "Makefile";

  # puae2021 is built from the 2.6.1 branch; master builds the puae core
  passthru.updateScript = unstableGitUpdater {
    branch = "2.6.1";
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Amiga emulator based on WinUAE (Version 2021)";
    homepage = "https://github.com/libretro/libretro-uae";
    license = lib.licenses.gpl2Only;
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
