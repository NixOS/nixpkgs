{
  lib,
  fetchCrate,
  openssl,
  pkg-config,
  rustPlatform,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fs-watcher-lsp";
  version = "0.2.0";

  __structuredAttrs = true;

  src = fetchCrate {
    version = finalAttrs.version;
    crateName = "fs_watcher_lsp";
    hash = "sha256-wk9rvrPJeZoyVcVpnSBiChWuHKMw/KjC84pqPvqGIdQ=";
  };

  cargoHash = "sha256-7V+rJGi/N++teA/mN31NsayWXeEIZxW+ccgJ0OYdoRQ=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  buildNoDefaultFeatures = false;
  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Little file system watcher LSP to reload your editor";
    changelog = "https://codeberg.org/Zentropivity/fs_watcher_lsp/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ landreussi ];
    mainProgram = "fs_watcher_lsp";
  };
})
