{
  lib,
  gitMinimal,
  buildGoModule,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "gitcs";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "hrtsegv";
    repo = "gitcs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-f/wiRE7E57LloRQ6WKRspMjFHrM/zWo7AOg6rGtCNZI=";
  };

  vendorHash = "sha256-vavujxInIqpY4tq0qtWUZ4ltM2TVyOIWU8MDrg1Tjrw=";

  env.CGO_ENABLED = 0;

  ldflags = [ "-s" ];

  nativeCheckInputs = [
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  preCheck = ''
    git config --global init.defaultBranch main
    bash ./setup-test.sh
  '';

  meta = {
    changelog = "https://github.com/hrtsegv/gitcs/releases/tag/v${finalAttrs.version}";
    description = "Scan local git repositories and generate a visual contributions graph";
    homepage = "https://github.com/hrtsegv/gitcs";
    license = lib.licenses.mit;
    mainProgram = "gitcs";
    maintainers = with lib.maintainers; [ phanirithvij ];
  };
})
