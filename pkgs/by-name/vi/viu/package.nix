{
  lib,
  rustPlatform,
  fetchFromGitHub,
  libsixel,
  withSixel ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "viu";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "atanunq";
    repo = "viu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kHSDLCfkkp9qCTNdWbT33tlnQgyEb57ZRZcWCdYPq7c=";
  };

  # tests need an interactive terminal
  doCheck = false;

  cargoHash = "sha256-AzvvTGJPVXcietfnnqVwblXfTO+8jDdiFPQs5cTITU4=";

  buildFeatures = lib.optional withSixel "sixel";
  buildInputs = lib.optional withSixel libsixel;

  meta = {
    description = "Command-line application to view images from the terminal written in Rust";
    homepage = "https://github.com/atanunq/viu";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      chuangzhu
      sigmanificient
    ];
    mainProgram = "viu";
  };
})
