{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "dosbox";
  version = "0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "dosbox-libretro";
    rev = "becf28bd945b18b588a9995bf7e4bcfd814050a9";
    hash = "sha256-a23cV8qIc+LweluJsNyL9QdPRVPhlofR0MAYgN94acc=";
    fetchSubmodules = true;
    # The Windows headers have names that only differ in case, which changes
    # the hash on case-insensitive filesystems
    postFetch = ''
      rm -r $out/libretro/win
    '';
  };

  makefile = "Makefile";
  makeFlags = [ "GIT_VERSION=${builtins.substring 0 7 finalAttrs.src.rev}" ];
  preBuild = "cd libretro";

  meta = {
    description = "Port of DOSBox-X to libretro";
    homepage = "https://github.com/libretro/dosbox-libretro";
    license = lib.licenses.gpl2Plus;
  };
})
