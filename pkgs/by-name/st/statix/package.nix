{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "statix";
  version = "push-unstable-2026-12-11";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "molybdenumsoftware";
    repo = "statix";
    rev = "a1dcd6254b73c3f8bc8990bf196fe9aff765a1d9";
    hash = "sha256-kHKNStSU5P+3TUIT5wU1NL48+DN4EDYljMJUhFhmPt0=";
  };

  cargoHash = "sha256-U7LiL5Oh43yKV5jWB7Vsbv4ufDNROMZHSU3jxH3md6M=";

  nativeCheckInputs = [ gitMinimal ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Lints and suggestions for the nix programming language";
    homepage = "https://github.com/molybdenumsoftware/statix";
    license = lib.licenses.mit;
    mainProgram = "statix";
    maintainers = with lib.maintainers; [
      mightyiam
      nerdypepper
      progrm_jarvis
    ];
  };
})
