{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "impacket-rs";
  version = "0.7.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nestho";
    repo = "impacket-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-U/4KkjgBSVcBTIo0CpUOvpiUtYDUItse/3Bp+8EXbuw=";
  };

  cargoHash = "sha256-D1b+wPVAQlRwK9QLKPz5770d47GBQJGh/ihubGOlHCY=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Impacket protocols and Active Directory tools";
    homepage = "https://github.com/nestho/impacket-rs";
    changelog = "https://github.com/nestho/impacket-rs/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "impacket-rs";
  };
})
