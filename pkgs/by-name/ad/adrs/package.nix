{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  oniguruma,
  gitMinimal,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "adrs";
  version = "0.15.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "joshrotenberg";
    repo = "adrs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i1RDEANXrF2i1Y7QfZedZDmXtYbAs7f+NrIAC7LiSWw=";
  };

  cargoHash = "sha256-6WufxEnSZxf5M6MM9lgq2J3IZxzeh96tNbZX573I+X4=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ oniguruma ];

  nativeCheckInputs = [ gitMinimal ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Command-line tool for managing Architectural Decision Records";
    homepage = "https://github.com/joshrotenberg/adrs";
    changelog = "https://github.com/joshrotenberg/adrs/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ dannixon ];
    mainProgram = "adrs";
  };
})
