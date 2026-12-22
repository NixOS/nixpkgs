{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "x1";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "xmil-libretro";
    rev = "b04001664e6f2620e04bc5408b3decda4a185f54";
    hash = "sha256-FPJpsrqdS4sD7PV9y2FvruiLEMpqtFOxPg9xJChwRrM=";
  };

  sourceRoot = "source";
  makefile = "libretro/Makefile.libretro";

  postPatch = ''
    substituteInPlace libretro/Makefile.libretro \
      --replace-fail 'XMIL_PATH := ..' 'XMIL_PATH := .' \
      --replace-fail 'CORE_DIR := .' 'CORE_DIR := libretro' \
      --replace-fail '--version-script=link.T' '--version-script=libretro/link.T'
  '';

  meta = {
    description = "Sharp X1 emulator core for libretro";
    homepage = "https://github.com/libretro/xmil-libretro";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
}
