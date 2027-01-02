{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rift-borders";
  version = "0.3.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acsandmann";
    repo = "riftborders";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yucNQnfvfw7W2/ZoSgLjOBDuRlnZy7zAqMInhfCmVD0=";
  };

  cargoHash = "sha256-DaCR2s1BnX+oWhX5cOHCFlwezREYMFMNBYD48mp17No=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Colored window borders to user windows on macOS";
    homepage = "https://github.com/acsandmann/riftborders";
    changelog = "https://github.com/acsandmann/riftborders/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ eveeifyeve ];
    mainProgram = "rift-borders";
    platforms = lib.platforms.darwin;
  };
})
