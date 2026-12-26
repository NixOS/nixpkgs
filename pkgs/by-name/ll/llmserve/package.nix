{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "llmserve";
  version = "0.0.11";

  src = fetchFromGitHub {
    owner = "AlexsJones";
    repo = "llmserve";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uN873bSIgyUUSYk5v2Reu0i8Ueei7g8xlmQQHNme9cE=";
  };

  cargoHash = "sha256-ljuxWEgz2hctL4QO+UuvYlM/BwgyuRmKWlnRnzwnqzY=";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "TUI for serving local LLM models";
    homepage = "https://github.com/AlexsJones/llmserve";
    changelog = "https://github.com/AlexsJones/llmserve/blob/v${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ afh ];
    mainProgram = "llmserve";
  };
})
