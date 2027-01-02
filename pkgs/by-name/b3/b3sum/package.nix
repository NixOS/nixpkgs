{
  lib,
  fetchCrate,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "b3sum";
  version = "1.8.9";

  src = fetchCrate {
    inherit (finalAttrs) version pname;
    hash = "sha256-C3fMCw01Eqvks1jBv0g+MuGXFN2enkVnTj+SXdU3RiA=";
  };

  cargoHash = "sha256-GBQJ0FASi7gMk0TasN9DCRFZgWulF0oAy3s8xIRNPSs=";

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "BLAKE3 cryptographic hash function";
    mainProgram = "b3sum";
    homepage = "https://github.com/BLAKE3-team/BLAKE3/";
    maintainers = with lib.maintainers; [
      fpletz
    ];
    license = with lib.licenses; [
      cc0
      asl20
    ];
    changelog = "https://github.com/BLAKE3-team/BLAKE3/releases/tag/${finalAttrs.version}";
  };
})
