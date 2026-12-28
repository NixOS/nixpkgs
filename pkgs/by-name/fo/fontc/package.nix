{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fontc";
  version = "3.0.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-5Ifl7iB7k6ttRWGyWaz0mvWG3oLBu9X5ZZW3bFVkjRU=";
  };

  cargoHash = "sha256-4tqJ86i6Iuz40ghvswiPasvK8JOzFpl1Sv1eaE4n5IY=";

  # skip `cargo test` because source code from crates.io doesn't include necessary resources for testing
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Wherein we pursue oxidizing fontmake";
    homepage = "https://github.com/googlefonts/fontc";
    changelog = "https://github.com/googlefonts/fontc/releases/tag/fontc-v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ shiphan ];
    mainProgram = "fontc";
  };
})
