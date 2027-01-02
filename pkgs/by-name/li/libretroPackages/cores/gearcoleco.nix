{
  lib,
  fetchFromGitHub,
  gitMinimal,
  gitUpdater,
  mkLibretroCore,
}:

mkLibretroCore (finalAttrs: {
  core = "gearcoleco";
  version = "1.8.3";

  src = fetchFromGitHub {
    owner = "drhelius";
    repo = "Gearcoleco";
    tag = finalAttrs.version;
    hash = "sha256-oe4JCUGsDy9ErDmuAqx7uYzNGj6ZUJnD5PwQfj/3bYo=";
  };

  sourceRoot = "source/platforms/libretro";
  makefile = "Makefile";

  extraNativeBuildInputs = [ gitMinimal ];

  # The libretro Makefile writes object files outside sourceRoot.
  postPatch = ''
    chmod -R u+w ../../src ../shared/dependencies/miniz
  '';

  # mkLibretroCore defaults to unstableGitUpdater, which expects a `rev`
  passthru.updateScript = gitUpdater { };

  meta = {
    description = "ColecoVision emulator core for libretro";
    homepage = "https://github.com/drhelius/Gearcoleco";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kaistarkk ];
  };
})
