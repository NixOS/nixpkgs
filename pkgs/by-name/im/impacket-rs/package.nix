{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "impacket-rs";
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nestho";
    repo = "impacket-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b3pC/mT6JXcNdDsq4THSfBgEpXKWqYkDYZtuwKNE6m8=";
  };

  cargoHash = "sha256-gMfu79EkgL0RvdgHRZ7RyFUOaxn9DcdKVlTX6gE2PTc=";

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
