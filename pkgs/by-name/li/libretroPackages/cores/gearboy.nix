{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "gearboy";
  version = "3.8.24";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Gearboy";
    tag = finalAttrs.version;
    hash = "sha256-885qrcciAVn8Xnr+A/yqX7SJhuh6RALzpOruVU28znw=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  # Otherwise read with git describe, the core reports "undefined"
  makeFlags = [ "GIT_VERSION=${finalAttrs.version}" ];

  # The libretro Makefile writes object files outside sourceRoot.
  postPatch = ''
    chmod -R u+w ../../src ../shared/dependencies/miniz
  '';

  # Old releases are tagged gearboy-<version>
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^([0-9.]+)$"
    ];
  };

  meta = {
    description = "Game Boy, Game Boy Color and Super Game Boy emulator core for libretro";
    homepage = "https://github.com/drhelius/Gearboy";
    license = lib.licenses.gpl3Plus;
  };
})
