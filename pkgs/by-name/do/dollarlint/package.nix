{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  installShellFiles,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "dollarlint";
  version = "0.1.29";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dollarlint";
    repo = "dollarlint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tpCYZB500ErWqANlRIDqSo+ShR5tIdNeS2McF+If6Go=";
  };

  vendorHash = "sha256-NFg4qkr0/jrwotK+QAj1Zr2onYZDMqcENvg47GCL4jc=";

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/dollarlint/dollarlint/internal/cli.version=${finalAttrs.version}"
  ];

  checkFlags =
    let
      testsToIgnore = [
        # Test hardcoded to assert that the version variable equals it's default value "dev"
        # https://github.com/dollarlint/dollarlint/blob/f99f37779a6663ae3ff820f5d2e026814803cbc3/internal/cli/cli_test.go#L715
        "TestHelpAndVersionCommands"
        # Issues HTTP request to https://json-schema.org/draft/2020-12/schema
        "TestLintEndToEndWithIgnoresAndAssociations"
        "TestSourceMapJSONPositions"
        "TestLintBranchErrorsOutputMode"

      ];
      testsToIgnorePattern = "^(${builtins.concatStringsSep "|" testsToIgnore})$";
    in
    [
      "-skip=${testsToIgnorePattern}"
    ];

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dollarlint \
        --bash <("$out/bin/dollarlint" completion bash) \
        --fish <("$out/bin/dollarlint" completion fish) \
        --zsh <("$out/bin/dollarlint" completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Schema validation for every JSON, YAML, & TOML file you've got";
    homepage = "https://dollarlint.dev/";
    downloadPage = "https://github.com/dollarlint/dollarlint";
    changelog = "https://github.com/dollarlint/dollarlint/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "dollarlint";
  };
})
