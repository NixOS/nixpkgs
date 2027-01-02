{
  lib,
  fetchFromGitHub,
  python3Packages,
  tesseract,
  writableTmpDirAsHomeHook,
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # Upstream requires MCP 1.x.
      fastmcp = final.fastmcp_3;
      fastmcp-slim = final.fastmcp-slim_3;
      mcp = final.mcp_1;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "pdf-mcp";
  version = "1.21.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jztan";
    repo = "pdf-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/CuVdfkJkc95JkZZZMA5euvdysdPObRcww+zImhCY5M=";
  };

  build-system = [ pythonPackages.hatchling ];

  pythonRelaxDeps = [
    "click"
    "joserfc"
    "mcp"
    "pydantic-settings"
  ];

  dependencies = with pythonPackages; [
    click
    fastmcp
    httpx
    joserfc
    numpy
    pydantic
    pydantic-settings
    pymupdf
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ tesseract ])
    "--set-default"
    "TESSDATA_PREFIX"
    "${tesseract}/share/tessdata"
  ];

  pythonImportsCheck = [ "pdf_mcp" ];

  nativeCheckInputs = [
    tesseract
    writableTmpDirAsHomeHook
  ]
  ++ (with pythonPackages; [
    pytestCheckHook
    pytest-asyncio
    pillow
  ]);

  # needs LLM API
  disabledTestPaths = [
    "tests/test_eval_coherence.py"
    "tests/test_release.py"
    "tests/test_demo_sample_pdf.py"
  ];

  # needs networking
  disabledTests = [ "test_rejects_text_html_content_type" ];

  pytestFlags = [
    "-m"
    "not slow"
    "--ignore-glob=*/test_benchmark_*.py"
  ];

  meta = {
    description = "MCP server that lets AI agents work through large PDFs without overflowing their context";
    homepage = "https://github.com/jztan/pdf-mcp";
    changelog = "https://github.com/jztan/pdf-mcp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ derdennisop ];
    mainProgram = "pdf-mcp";
    platforms = lib.platforms.unix;
  };
})
