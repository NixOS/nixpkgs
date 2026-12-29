{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "yardstick";
  version = "0.17.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "anchore";
    repo = "yardstick";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HssQ2MSd/0L+yHm2cu7t6R713Hxm74kFXiC4LuxdRcI=";
  };

  vendorHash = "sha256-vIEI44chcWvAHsH6qzwQs/xn4TbnMMTHjkOTFqp1Wqs=";

  subPackages = [ "cmd/yardstick" ];

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
    "-X=main.gitCommit=${finalAttrs.src.rev}"
    "-X=main.buildDate=1970-01-01T00:00:00Z"
    "-X=main.gitDescription=${finalAttrs.src.rev}"
  ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to compare vulnerability scanners results";
    homepage = "https://github.com/anchore/yardstick";
    changelog = "https://github.com/anchore/yardstick/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "yardstick";
  };
})
