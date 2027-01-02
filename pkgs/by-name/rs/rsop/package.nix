{
  lib,
  rustPlatform,
  fetchFromCodeberg,
  pkg-config,
  pcsclite,
  nix-update-script,
  testers,
  rsop,
  stdenv, # for meta.broken
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rsop";
  version = "0.15.1";

  src = fetchFromCodeberg {
    owner = "heiko";
    repo = "rsop";
    rev = "rsop/v${finalAttrs.version}";
    hash = "sha256-eQA6O7fiuPgV2YR52AhuEqC75y8h3whfPqjhV5BEmZI=";
  };

  cargoHash = "sha256-q8AlOTQTzZbYgxAwxZT6cgad5BFTM1M6qySLDhs+AAM=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ pcsclite ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      command = "rsop version";
      package = rsop;
    };
  };

  meta = {
    homepage = "https://codeberg.org/heiko/rsop";
    description = "Stateless OpenPGP (SOP) based on rpgp";
    license = with lib.licenses; [
      mit
      asl20
      cc0
    ];
    maintainers = with lib.maintainers; [ nikstur ];
    mainProgram = "rsop";
  };
})
