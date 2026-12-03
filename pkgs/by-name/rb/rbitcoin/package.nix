{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "rbitcoin";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "rbitcoin-org";
    repo = "rbitcoin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lWajvB0BozA+ww28sB38ov0vAyxR1ocLlJu90u9JBas=";
  };

  cargoHash = "sha256-o4fIoC8X+mGAtsmkUyONxWIaGUWgxfgUmTZfpCboifg=";

  cargoBuildFlags = [
    "-p"
    "rbitcoin-node"
    "-p"
    "rbitcoin-cli"
  ];

  # The consensus suite reads Bitcoin Core's test vectors from a git submodule
  # it tries to fetch on demand, and the P2P suite depends on wall-clock
  # timeouts. Neither works in the build sandbox.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Bitcoin full node and command-line client written in Rust";
    homepage = "https://github.com/rbitcoin-org/rbitcoin";
    changelog = "https://github.com/rbitcoin-org/rbitcoin/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [
      niteshbalusu11
      prusnak
    ];
    mainProgram = "rbitcoin-node";
  };
})
