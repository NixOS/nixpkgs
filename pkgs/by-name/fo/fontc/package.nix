{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fontc";
  version = "2.0.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "googlefonts";
    repo = "fontc";
    tag = "fontc-v${finalAttrs.version}";
    hash = "sha256-j4kgJDNvxASJjPofaPbqa8tzJWcsQ9tKZnmS5Pg7NhY=";
  };
  buildAndTestSubdir = "fontc";

  cargoHash = "sha256-BZ4XhpJXkjYIW9nM4CAiIkI5kVRiXYu3jPPovidyfvc=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "fontc-v(.*)"
    ];
  };

  meta = {
    description = "Wherein we pursue oxidizing fontmake";
    homepage = "https://github.com/googlefonts/fontc";
    changelog = "https://github.com/googlefonts/fontc/releases/tag/fontc-v${finalAttrs.version}";
    license = lib.licenses.OR [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    maintainers = with lib.maintainers; [ shiphan ];
    mainProgram = "fontc";
  };
})
