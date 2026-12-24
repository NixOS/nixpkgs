{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  openssl,
  zlib,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tracel-cli";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "tracel-ai";
    repo = "tracel-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tDlPRIxqJRj7DkdjOdLpKyiAjmYChyEnH9R0yvda6Fw=";
  };

  __structuredAttrs = true;

  buildAndTestSubdir = "crates/tracel-cli";

  cargoHash = "sha256-5xIQ0bTBs+M6G+1z1opC7cnI0qwNlbf8QHvUg/87a/o=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    openssl
    # Pulled in by flate2
    zlib
  ];

  # For tests that compare stdout stuff
  env.NO_COLOR = "1";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line tool for interacting with Burn Central";
    longDescription = ''
      The Burn Central CLI (burn) is the command-line tool for interacting
      with Burn Central, the centralized platform for experiment tracking,
      model sharing, and deployment for Burn users.
    '';
    homepage = "https://github.com/tracel-ai/tracel-cli";
    changelog = "https://github.com/tracel-ai/tracel-cli/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ kilyanni ];
    mainProgram = "tracel";
  };
})
