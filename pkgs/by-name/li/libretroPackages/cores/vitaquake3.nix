{
  lib,
  stdenv,
  fetchFromGitHub,
  libGL,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "vitaquake3";
  version = "0-unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "vitaquake3";
    rev = "f38d28eeae6c6435b4e3c8e539449d42976ce315";
    hash = "sha256-JoGmaVh4zvqaCWeli4UVy7rGJE5+WwoMkAfR3ImASQM=";
  };

  extraBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libGL ];

  makefile = "Makefile";

  meta = {
    description = "Port of vitaQuakeIII to libretro";
    homepage = "https://github.com/libretro/vitaquake3";
    license = lib.licenses.gpl3Plus;
  };
}
