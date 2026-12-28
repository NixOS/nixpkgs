{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "statix";
  version = "0.6.0-unstable-2026-12-22";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "molybdenumsoftware";
    repo = "statix";
    rev = "76ab2af3b8d8a0a3d75f08935c8e6aaa88f7f1c8";
    hash = "sha256-UH8JPeHWJGfwxMr+XnBQUqQKU3/wpczsSBNVSViWLqo=";
  };

  cargoHash = "sha256-Ct2seWHe9lbAqXDKGFQQuutryH4tRhQUxsuIzzN3j3E=";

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
