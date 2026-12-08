{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rom";
  version = "0.6.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "manic-systems";
    repo = "rom";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NbXo/IRrHKsDzfx4LcuAknl8yE0bQgaKy6PurVjDd7M=";
  };

  cargoHash = "sha256-KfuWCnh8O6/z5HOh+k+QYWpE+JFGUhM7U8VcTNpoiaI=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Flamboyant output monitor for the Nix build tool";
    homepage = "https://github.com/manic-systems/rom";
    changelog = "https://github.com/manic-systems/rom/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.eupl12;
    maintainers = with lib.maintainers; [
      faukah
      amaanq
      NotAShelf
      qweered
    ];
    mainProgram = "rom";
  };
})
