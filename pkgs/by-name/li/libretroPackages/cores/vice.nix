{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  type ? "x64",
}:
mkLibretroCore {
  core = "vice-${type}";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "vice-libretro";
    rev = "cd72607de795d70fee50b77b8ada053c7847ef55";
    hash = "sha256-YovmRMJNLWJUX/v7ZSAlBCO0R40Wolqzp9ITDfCfcJ8=";
  };

  makefile = "Makefile";

  env = {
    EMUTYPE = "${type}";
    # The bundled zlib defines fdopen to NULL on darwin
    NIX_CFLAGS_COMPILE = "-Dfdopen=fdopen";
  };

  meta = {
    description = "Port of vice to libretro";
    homepage = "https://github.com/libretro/vice-libretro";
    license = lib.licenses.gpl2;
  };
}
