{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "geartowns";
  version = "1.0.15";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Geartowns";
    tag = finalAttrs.version;
    hash = "sha256-gb+Yj8a3tXT1FG8IEakk0TcBwFp/IPsK5N2yLDtO4Qk=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  # Otherwise read with git describe, the core reports "undefined"
  makeFlags = [ "GIT_VERSION=${finalAttrs.version}" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fujitsu FM Towns emulator core for libretro";
    homepage = "https://github.com/drhelius/Geartowns";
    license = lib.licenses.gpl3Plus;
  };
})
