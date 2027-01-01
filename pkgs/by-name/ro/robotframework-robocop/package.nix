{
  lib,
  makeWrapper,
  python3,
  fetchFromGitHub,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "robotframework-robocop";
  version = "9.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "MarketSquare";
    repo = "robotframework-robocop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u5KXSThEHmgpAD8pxiiwhKLxNwBd+OoU6cYafKaYf5g=";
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

  nativeBuildInputs = [ makeWrapper ];

  postFixup = ''
    wrapProgram $out/bin/robocop-mcp \
      --prefix PYTHONPATH : "${python3.pkgs.makePythonPath finalAttrs.passthru.optional-dependencies.mcp}"
  '';

  pythonImportsCheck = [
    "robocop"
    "robocop.mcp.server"
  ];

  nativeCheckInputs = [
    python3.pkgs.pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.mcp;

  enabledTestPaths = [ "tests" ];

  disabledTests = [
    # Parallel output order is nondeterministic
    "test_parallel_fix_matches_serial"
    "test_parallel_formatting_matches_serial"
  ];

  meta = {
    description = "Static code analysis tool (linter) and code formatter for Robot Framework";
    homepage = "https://robocop.dev";
    changelog = "https://github.com/MarketSquare/robotframework-robocop/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
    mainProgram = "robocop";
  };
})
