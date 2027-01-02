{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "lowresnx";
  version = "0-unstable-2026-09-30";

  src = fetchFromGitHub {
    owner = "timoinutilis";
    repo = "lowres-nx";
    rev = "63d5988f74e1eea2ecd6ea0445a8ce260b0a9822";
    hash = "sha256-Z2JclvJrj8pzH3pDDxprWOh8TtonPdtWMlkqQrCmBlY=";
  };

  makefile = "Makefile";
  preBuild = "cd platform/LibRetro";

  meta = {
    description = "Port of LowRes NX to libretro";
    homepage = "https://github.com/timoinutilis/lowres-nx";
    license = lib.licenses.zlib;
  };
}
