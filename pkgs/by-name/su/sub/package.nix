{
  lib,
  fetchFromGitHub,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sub";
  version = "2.3.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "juanibiapina";
    repo = "sub";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iE8b912YGlJ3ibezxScrc9T0up7jVjECPWtbr0edIuo=";
  };

  cargoHash = "sha256-xssWBuVJceVzP60cg2ONtJ8Q4QQI5RRu+DHf2LCkNAE=";

  strictDeps = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool for dynamically generating rich CLIs from scripts";
    homepage = "https://github.com/juanibiapina/sub";
    changelog = "https://github.com/juanibiapina/sub/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "sub";
    maintainers = with lib.maintainers; [ yueyinqiu ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
