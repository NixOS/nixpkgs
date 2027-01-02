{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sis";
  version = "1.0.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-g8GKVXiYoTp7RUO54U20JloqbvSsCrBQmeYzBVeUqug=";
  };

  cargoHash = "sha256-zDLg9aEWn35ux9GZz9dSKQEjK/mvCfDEKjrL1LqCWng=";

  __structuredAttrs = true;
  strictDeps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal UI for systemd units, timers, sockets and the journal";
    homepage = "https://code.kmein.de/sis";
    changelog = "https://code.kmein.de/sis/tree/CHANGELOG.md?h=v${finalAttrs.version}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      kmein
      tfc
    ];
    mainProgram = "sis";
    platforms = lib.platforms.linux;
  };
})
