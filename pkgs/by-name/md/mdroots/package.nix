{
  # core
  lib,
  fetchFromGitHub,
  rustPlatform,

  # buildInputs
  sqlite,

  # nativeCheckInputs
  gitMinimal,

  # nativeInstallCheckInputs
  versionCheckHook,

  # passthru
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdroots";
  version = "0.4.4";

  src = fetchFromGitHub {
    owner = "martintrojer";
    repo = "mdroots";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KZNq8iDM4Ct7uoLD9hkNnTiTtu/yneFWimSdaTA4sqM=";
  };

  cargoHash = "sha256-0TcY4Ve4b2DIdsSQ71RK5fXGUGr1ZJi8skg7jRNb3RY=";

  __structuredAttrs = true;
  strictDeps = true;

  buildInputs = [ sqlite ];

  cargoBuildFlags = [
    "--package"
    "mdroots-cli"
    "--bin"
    "mdroots"
  ];

  nativeCheckInputs = [ gitMinimal ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Markdown and org language server and CLI with zero-config root discovery";
    homepage = "https://github.com/martintrojer/mdroots";
    changelog = "https://github.com/martintrojer/mdroots/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ martintrojer ];
    mainProgram = "mdroots";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
