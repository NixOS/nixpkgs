{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "gearlynx";
  version = "1.2.42";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Gearlynx";
    tag = finalAttrs.version;
    hash = "sha256-YWhcgIqMzAmmOXKimdDjnqEveG17N6fBKQbm8POxnVs=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  # Otherwise read with git describe, the core reports "undefined"
  makeFlags = [ "GIT_VERSION=${finalAttrs.version}" ];

  # The libretro Makefile writes object files outside sourceRoot.
  postPatch = ''
    chmod -R u+w ../../src ../shared/dependencies/miniz
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Atari Lynx emulator core for libretro";
    homepage = "https://github.com/drhelius/Gearlynx";
    license = lib.licenses.gpl3Plus;
  };
})
