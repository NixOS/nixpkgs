{
  lib,
  fetchFromGitHub,
  gitUpdater,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "markitdown-mcp";
  version = "0.1.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "markitdown";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I+9fj//PIqXYRJhSyu0nmeV4K8N2nQl1idgtUDmFXvY=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/markitdown-mcp";

  # MCP versions independently; track the monorepo release used by this package.
  postPatch = ''
    substituteInPlace src/markitdown_mcp/__about__.py \
      --replace-fail \
        '__version__ = "0.0.1a9"' \
        '__version__ = "${finalAttrs.version}"'
  '';

  build-system = [
    python3Packages.hatchling
  ];

  dependencies =
    with python3Packages;
    [
      markitdown
      mcp
      requests
    ]
    ++ markitdown.optional-dependencies.all;

  pythonImportsCheck = [
    "markitdown_mcp"
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
  ];

  passthru.updateScript = gitUpdater { };

  meta = {
    description = "MCP server for the markitdown library";
    homepage = "https://github.com/microsoft/markitdown/tree/main/packages/markitdown-mcp";
    changelog = "https://github.com/microsoft/markitdown/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = python3Packages.markitdown.meta.maintainers;
    mainProgram = "markitdown-mcp";
    platforms = lib.platforms.all;
  };
})
