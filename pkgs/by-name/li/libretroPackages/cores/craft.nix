{
  lib,
  fetchFromGitHub,
  libGL,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "craft";
  version = "0-unstable-2026-09-20";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "Craft";
    rev = "f30e7b4b1d1406c750a504583adf0cc88449a699";
    hash = "sha256-A0ivBlUxafckWxC1RHp4yZF7lF5SoTVyDtgY59SumyU=";
  };

  extraBuildInputs = [ libGL ];

  # Otherwise read with git describe, the core reports an empty version
  makeFlags = [ "GIT_VERSION=${lib.substring 0 7 finalAttrs.src.rev}" ];

  meta = {
    description = "Port of Craft, a simple Minecraft clone, to libretro";
    homepage = "https://github.com/libretro/Craft";
    license = lib.licenses.mit;
  };
})
