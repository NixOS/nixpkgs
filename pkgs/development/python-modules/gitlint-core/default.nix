{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  arrow,
  click,
  sh,
  pytestCheckHook,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "gitlint-core";
  version = "0.19.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jorisroovers";
    repo = "gitlint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4SGkkC4LjZXTDXwK6jMOIKXR1qX76CasOwSqv8XUrjs=";
  };

  # Upstream split the project into gitlint and gitlint-core to
  # simplify the dependency handling
  sourceRoot = "${finalAttrs.src.name}/gitlint-core";

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    arrow
    click
    sh
  ];

  nativeCheckInputs = [
    gitMinimal
    pytestCheckHook
    versionCheckHook
  ];

  pythonImportsCheck = [
    "gitlint"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linting for your git commit messages";
    homepage = "https://jorisroovers.com/gitlint/";
    changelog = "https://github.com/jorisroovers/gitlint/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      ethancedwards8
      fab
      matthiasbeyer
    ];
    mainProgram = "gitlint";
  };
})
