{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  unstableGitUpdater,
}:
mkLibretroCore {
  core = "puae2021";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
    rev = "7cb57adb4b83f7d00c02c34f84a400afd4d0613e";
    hash = "sha256-OY/6bIojdscnOZiFtdROlhssVRfu9qrP6XMkAu7BZ9M=";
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
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
