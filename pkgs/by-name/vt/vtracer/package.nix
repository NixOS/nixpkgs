{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vtracer";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "visioncortex";
    repo = "vtracer";
    tag = finalAttrs.version;
    hash = "sha256-qrxhDaBg+6VV2tw6aj5b0i7Kd0PM1MC/b4leqUKpJuw=";
  };

  cargoHash = "sha256-OpxUQ2Clbyws5tGC0TX+rDxVfUd4xna7yVw2BuqDmxc=";

  meta = {
    description = "Raster to Vector Graphics Converter";
    homepage = "https://github.com/visioncortex/vtracer";
    changelog = "https://github.com/visioncortex/vtracer/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sandptel ];
    mainProgram = "vtracer";
  };
})
