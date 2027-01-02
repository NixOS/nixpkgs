{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  libGLU,
  libGL,
}:
mkLibretroCore {
  core = "melonds";
  version = "0-unstable-2026-12-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "melonds";
    rev = "e67278ed388452bce6d41b54180d26065fd65e21";
    hash = "sha256-QaPKrQ7Ny2Ru2U6FE9hWGyzgjcnJ/XA0l4em0ubIMEM=";
  };

  extraBuildInputs = [
    libGLU
    libGL
  ];
  makefile = "Makefile";

  meta = {
    description = "Port of MelonDS to libretro";
    homepage = "https://github.com/libretro/melonds";
    license = lib.licenses.gpl3Only;
  };
}
