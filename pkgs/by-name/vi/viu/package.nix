{
  lib,
  rustPlatform,
  fetchFromGitHub,
  libsixel,
  withSixel ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "viu";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "atanunq";
    repo = "viu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PYVOOsoK1SVHK1Ek3FZwmcjvzWTxGijI/SkYd6rC6N4=";
  };

  # tests need an interactive terminal
  doCheck = false;

  cargoHash = "sha256-ATTJxoly4/dbJCexPRa5hfkZ9pqNMRQxa13oKNB0RWQ=";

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
