{
  lib,
  fetchFromGitHub,
  gitMinimal,
  mkLibretroCore,
  nix-update-script,
}:

mkLibretroCore (finalAttrs: {
  core = "gearsystem";
  version = "3.9.12";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "gearsystem";
    tag = finalAttrs.version;
    hash = "sha256-KMPhP8VHqDIGVTzmLo0a5HM84Wlef41whiXR3S9YQ0M=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  extraNativeBuildInputs = [ gitMinimal ];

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
