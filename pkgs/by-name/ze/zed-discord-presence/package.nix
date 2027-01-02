{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libgit2,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zed-discord-presence";
  version = "0.13.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "xhyrom";
    repo = "zed-discord-presence";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eDJDMbn7sfzhkya3TyQrDEZUJFYsmuHGHlW4tlOdekk=";
  };

  cargoBuildFlags = [ "--package=discord-presence-lsp" ];
  cargoHash = "sha256-BPTebc34K6OlzYjy57MpY60zuEveqagZ0gouLnrEdlc=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libgit2 ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Discord rich presence for Zed";
    homepage = "https://github.com/xhyrom/zed-discord-presence";
    changelog = "https://github.com/xhyrom/zed-discord-presence/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ bddvlpr ];
    mainProgram = "discord-presence-lsp";
  };
})
