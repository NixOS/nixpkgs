{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "dosbox";
  version = "0-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "dosbox-libretro";
    rev = "db95393f0e98d3dfa49f2d23eba55eec80c57e99";
    hash = "sha256-G/6SxUQh5yqRSbYFsbxD7LjAa/5fdQqEfA7UjJwJU7U=";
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
