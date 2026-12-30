{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  libGLU,
  libGL,
}:
mkLibretroCore {
  core = "melonds";
  version = "0-unstable-2026-12-24";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "melonds";
    rev = "77c89bc0bb0e3e01f84336324c55962493ecbe36";
    hash = "sha256-KrkQAjPtWghJLJnrr7UFDf6D7ZHSOs/1N/veTOaL+yk=";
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
