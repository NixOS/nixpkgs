{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "stella";
  version = "0-unstable-2026-11-27";

  src = fetchFromGitHub {
    owner = "stella-emu";
    repo = "stella";
    rev = "640f716035a3386e0ed3d4e38f32398cfcbb7296";
    hash = "sha256-VnsPIHzeg4pm/bxy21RUs6y/aDqaSG4J6LDkHK45rQ8=";
  };

  makefile = "Makefile";
  preBuild = "cd src/os/libretro";
  dontConfigure = true;

  meta = {
    description = "Port of Stella to libretro";
    homepage = "https://github.com/stella-emu/stella";
    license = lib.licenses.gpl2Only;
  };
}
