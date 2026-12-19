{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gcc,
}:

rustPlatform.buildRustPackage rec {
  pname = "pmd-lang";
  version = "1.0.28";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "PMD-Lang";
    repo = "pmd";
    rev = "v${version}";
    hash = "sha256-FueOd9mdG408b+l5P2Tu87qvTPXt8UOWxSuKuskSxWQ=";
  };

  cargoHash = "sha256-nelFm+AauEQROPQjifdMMd87xQ8qXnDkqXR3e+/De0Y=";

  # Statically linked SQLite amalgamation (see build.rs).
  PMD_STATIC_SQLITE = "1";
  nativeBuildInputs = [ gcc ];

  # This test runs a native binary that is not available in the sandbox.
  checkFlags = [
    "--skip=language_phase7_interpreter_and_native"
  ];

  meta = {
    description = "128-bit binary programming language designed for AI agents";
    homepage = "https://pmdlang.com";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "pmd";
    maintainers = with lib.maintainers; [ pmdlang ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
