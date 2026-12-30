{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "lutro";
  version = "0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-lutro";
    rev = "7784e02033bf9d786ba55ea1fd33cb0c06fc66b4";
    hash = "sha256-1rb1Xw/fckPBzlYvDfP2MOO6jL78f7/V3e/eJ4FosOA=";
  };

  makefile = "Makefile";
  makeFlags = [ "GIT_VERSION=-${builtins.substring 0 7 finalAttrs.src.rev}" ];

  meta = {
    description = "Lua game framework for libretro following the LÖVE API";
    homepage = "https://github.com/libretro/libretro-lutro";
    license = lib.licenses.mit;
  };
})
