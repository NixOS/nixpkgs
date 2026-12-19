{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "todocheck";
  version = "0.6.1";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "presmihaylov";
    repo = "todocheck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NXFRlwkx2ZYADIduBA0UYbbeclvMgP3UrYFJBsfWHHs=";
  };

  vendorHash = "sha256-qLCdKJVfy2Rb6KGOtLUmVgyJ2jsEJyNOo8l59e4wwPQ=";

  excludedPackages = [
    "testcases"
    "testing/scenarios"
  ];

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  checkFlags = [ "-skip=^TestHashTagTodosWithGithub$" ];

  # Scenario tests expect the binary in the source root.
  preCheck = ''
    cp "$GOPATH/bin/todocheck" ./todocheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linter for annotated TODO comments";
    homepage = "https://github.com/presmihaylov/todocheck";
    changelog = "https://github.com/presmihaylov/todocheck/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "todocheck";
  };
})
