{
  lib,
  python3,
  fetchFromGitHub,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "robotframework-robocop";
  version = "9.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "MarketSquare";
    repo = "robotframework-robocop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kBxwTmH+xoBpRkLs0aECcXHsO1XHYaKhFVW5vi8ooeE=";
  };

  build-system = with python3.pkgs; [ hatchling ];

  dependencies = with python3.pkgs; [
    jinja2
    msgpack
    pathspec
    platformdirs
    rich
    robotframework
    tomli-w
    typer
    typing-extensions
  ];

  optional-dependencies = with python3.pkgs; {
    mcp = [
      fastmcp
      pydantic
    ];
  };

  # fastmcp is broken with mcp >= 2, so robocop-mcp fails on import.
  # Restore robocop-mcp when fastmcp builds again.
  postInstall = ''
    rm $out/bin/robocop-mcp
  '';

  pythonImportsCheck = [ "robocop" ];

  nativeCheckInputs = [
    python3.pkgs.pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "tests" ];

  meta = {
    description = "Static code analysis tool (linter) and code formatter for Robot Framework";
    homepage = "https://robocop.dev";
    changelog = "https://github.com/MarketSquare/robotframework-robocop/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
    mainProgram = "robocop";
  };
})
