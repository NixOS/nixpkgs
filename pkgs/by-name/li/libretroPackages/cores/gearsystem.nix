{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "gearsystem";
  version = "3.9.27";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "gearsystem";
    tag = finalAttrs.version;
    hash = "sha256-gLlp75fJcJ5MO+VNDWze2uPTLydMmb6FgB90Ow6CMeM=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  # Otherwise read with git describe, the core reports "undefined"
  makeFlags = [ "GIT_VERSION=${finalAttrs.version}" ];

  # The libretro Makefile writes object files outside sourceRoot.
  postPatch = ''
    chmod -R u+w ../../src ../shared/dependencies
  '';

  # Old releases are tagged gearsystem-<version>
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^([0-9.]+)$"
    ];
  };

  meta = {
    description = "Sega Master System, Game Gear, and SG-1000 emulator core for libretro";
    homepage = "https://github.com/drhelius/gearsystem";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
})
