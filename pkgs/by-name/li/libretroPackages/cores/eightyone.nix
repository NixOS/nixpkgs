{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "81";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "81-libretro";
    rev = "23d3c04f6b0ad608a70a6a958aa2164952a35444";
    hash = "sha256-/5SC7RVYZeG3iwdHn58LabtY5pHMMWOAD8Nuw5Deo7s=";
  };

  # The register keyword was removed in C++17
  env.NIX_CFLAGS_COMPILE = "-Wno-register";

  meta = {
    description = "Port of EightyOne to libretro";
    homepage = "https://github.com/libretro/81-libretro";
    license = lib.licenses.gpl3Only;
  };
}
