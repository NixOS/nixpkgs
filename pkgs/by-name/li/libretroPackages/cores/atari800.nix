{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore rec {
  core = "atari800";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-atari800";
    rev = "6e9be66945185083ad5eb58c19c22383a54b9f41";
    hash = "sha256-AjV3157aB7q2r3+HqMuZczp/jdJaP8IAYJGkYls4czM=";
  };

  makefile = "Makefile";
  makeFlags = [ "GIT_VERSION=${builtins.substring 0 7 src.rev}" ];

  # The bundled zlib defines fdopen to NULL on darwin
  env.NIX_CFLAGS_COMPILE = "-Dfdopen=fdopen";

  meta = {
    description = "Port of Atari800 to libretro";
    homepage = "https://github.com/libretro/libretro-atari800";
    license = lib.licenses.gpl2Only;
  };
}
