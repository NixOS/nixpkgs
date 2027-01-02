{
  buildFishPlugin,
  fetchFromGitHub,
  lib,
}:
buildFishPlugin (finalAttrs: {
  pname = "nvm";
  version = "3.1.0";
  src = fetchFromGitHub {
    owner = "jorgebucaran";
    repo = "nvm.fish";
    tag = finalAttrs.version;
    hash = "sha256-kZeMx1hWuH9aH/+lSjWGCXlEYNxFZGDesowN0So3Og8=";
  };

  meta = {
    description = "Node.js version manager you'll adore, crafted just for Fish";
    homepage = "https://github.com/jorgebucaran/nvm.fish";
    changelog = "https://github.com/jorgebucaran/nvm.fish/releases/tag/${finalAttrs.version}/CHANGELOG.md";
    downloadPage = "https://github.com/jorgebucaran/nvm.fish/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ pta2002 ];
  };
})
