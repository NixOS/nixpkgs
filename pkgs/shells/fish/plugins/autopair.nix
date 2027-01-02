{
  lib,
  buildFishPlugin,
  fetchFromGitHub,
}:
buildFishPlugin (finalAttrs: {
  pname = "autopair";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "jorgebucaran";
    repo = "autopair.fish";
    tag = finalAttrs.version;
    hash = "sha256-0AfTMlmwwkPzI6uOAhfrdo5tW1Ff3ClT5riZiFy3T6E=";
  };

  meta = {
    description = "Auto-complete matching pairs in the Fish command line";
    homepage = "https://github.com/jorgebucaran/autopair.fish";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      figsoda
      kidonng
    ];
  };
})
