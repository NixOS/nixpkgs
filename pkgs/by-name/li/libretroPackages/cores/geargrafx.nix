{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "geargrafx";
  version = "1.9.0";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Geargrafx";
    tag = finalAttrs.version;
    hash = "sha256-ysorJ6O+vNtmyMg9Wl367ZkpgZwmlOPEBFCb2dO9jFE=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  # Otherwise read with git describe, the core reports "undefined"
  makeFlags = [ "GIT_VERSION=${finalAttrs.version}" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "PC Engine, TurboGrafx-16 and SuperGrafx emulator core for libretro";
    homepage = "https://github.com/drhelius/Geargrafx";
    license = lib.licenses.gpl3Plus;
  };
})
