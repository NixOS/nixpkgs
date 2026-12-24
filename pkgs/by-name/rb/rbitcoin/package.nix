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
  version = "0.10.3";

  src = fetchFromGitHub {
    owner = "rbitcoin-org";
    repo = "rbitcoin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vOGEt8wILzP7bEi5OdZxe+t52dLWtkuzlRgLib/BuSM=";
  };

  cargoHash = "sha256-Ko0YZKuieznXYjvJCTA813JvBNVuCqFoU2lAFZRAgjU=";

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
