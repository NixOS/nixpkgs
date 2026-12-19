{
  lib,
  fetchFromGitHub,
  rustPlatform,
  testers,
  nix-update-script,
  biscuit-cli,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "biscuit-cli";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "eclipse-biscuit";
    repo = "biscuit-cli";
    tag = finalAttrs.version;
    sha256 = "sha256-VDUHUnQ+rgyW0c27viYXPfEj5c2YTeI05kjdwMgEOXM=";
  };

  cargoHash = "sha256-NbG5TtEIJ/g5XTuXcB57GifjiGgvxLsnI9xn8DwQlo0=";

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      inherit (finalAttrs) version;
      package = biscuit-cli;
      command = "biscuit --version";
    };
  };

  meta = {
    description = "CLI to generate and inspect biscuit tokens";
    homepage = "https://www.biscuitsec.org/";
    maintainers = with lib.maintainers; [ shlevy ];
    license = lib.licenses.bsd3;
    mainProgram = "biscuit";
  };
})
