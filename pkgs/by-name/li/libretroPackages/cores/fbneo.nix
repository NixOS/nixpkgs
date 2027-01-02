{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "fbneo";
  version = "0-unstable-2026-12-21";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "fbneo";
    rev = "88e7f4a5966d1f5f6e9a6ea889c406dce7b3d4ab";
    hash = "sha256-D8bvyKJRa3Izf4qWqttrgLW5gUwjNq8+S6hW458/1Xk=";
  };

  makefile = "Makefile";
  preBuild = "cd src/burner/libretro";

  meta = {
    description = "Port of FBNeo to libretro";
    homepage = "https://github.com/libretro/fbneo";
    license = lib.licenses.unfreeRedistributable;
  };
}
