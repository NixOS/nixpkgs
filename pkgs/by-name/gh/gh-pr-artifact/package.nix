{
  lib,
  fetchFromGitHub,
  buildGo127Module,
  nix-update-script,
  installAgentSkills,
}:

buildGo127Module (finalAttrs: {
  pname = "gh-pr-artifact";
  version = "0.5.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "github";
    repo = "gh-pr-artifact";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dhGbMOHe7HMd13Tw+r9sNnRVd/uQ0Awl8AHurOLXfho=";
  };

  vendorHash = "sha256-LBa/sMpbPbgMGct6BkKrjWm6QEHM/9PDikChx+ZNSKs=";

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installAgentSkills
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "GitHub CLI extension to publish Markdown and HTML reports to pull requests";
    homepage = "https://github.com/github/gh-pr-artifact";
    changelog = "https://github.com/github/gh-pr-artifact/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ niklasravnsborg ];
    mainProgram = "gh-pr-artifact";
  };
})
