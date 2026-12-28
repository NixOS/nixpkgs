{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vtracer";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "visioncortex";
    repo = "vtracer";
    tag = finalAttrs.version;
    hash = "sha256-qvckgy6lk6X9CrTQDQDrZjhlcW6rvvxMdejCgg7K88s=";
  };

  cargoHash = "sha256-JAe3F3gqwMvywczJVeeUYR1M54acbml0z+l+2g0gX/o=";

  meta = {
    description = "Raster to Vector Graphics Converter";
    homepage = "https://github.com/visioncortex/vtracer";
    changelog = "https://github.com/visioncortex/vtracer/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sandptel ];
    mainProgram = "vtracer";
  };
})
