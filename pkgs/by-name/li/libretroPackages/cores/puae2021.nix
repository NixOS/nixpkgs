{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  unstableGitUpdater,
}:
mkLibretroCore {
  core = "puae2021";
  version = "0-unstable-2026-12-29";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-uae";
    rev = "7a985e9314a97a27b300c87f5b609ccca14a8785";
    hash = "sha256-/edIkhMdFYb74f0aYgszs4S6XhTmq9xoPB/82TP1j90=";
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
