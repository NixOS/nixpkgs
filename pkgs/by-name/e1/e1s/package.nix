{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "e1s";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "keidarcy";
    repo = "e1s";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vWr6tHLCXB05HbMOTwacW/MTAxV2WVhpd/6WJdW0ZFc=";
  };

  vendorHash = "sha256-U4BQoW4ooT7+A1nMsnq5Mfo5jBp8CxzSkH2/MuSJYwo=";

  meta = {
    description = "Easily Manage AWS ECS Resources in Terminal";
    homepage = "https://github.com/keidarcy/e1s";
    changelog = "https://github.com/keidarcy/e1s/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "e1s";
    maintainers = with lib.maintainers; [
      zelkourban
      karstx
    ];
  };
})
