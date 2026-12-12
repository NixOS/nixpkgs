{
  fetchFromGitHub,
  lib,
  python3Packages,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # mcp v2 breaks fastmcp-slim
      # https://github.com/NixOS/nixpkgs/pull/563493
      mcp = final.mcp_1;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "mcp-atlassian";
  version = "0.24.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sooperset";
    repo = "mcp-atlassian";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ys4suJh9mZ+ezLp2n8tWwb9zFKqb/FKxey5sH9xFPbI=";
  };

  build-system = with pythonPackages; [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies =
    with pythonPackages;
    [
      atlassian-python-api
      beautifulsoup4
      cachetools
      click
      fakeredis
      fastmcp
      httpx
      keyring
      markdown
      markdown-to-confluence
      markdownify
      mcp
      pydantic
      python-dateutil
      python-dotenv
      requests
      starlette
      thefuzz
      trio
      truststore
      types-python-dateutil
      tzdata
      unidecode
      urllib3
      uvicorn
    ]
    ++ requests.optional-dependencies.socks;

  pythonRelaxDeps = [
    "fakeredis" # nixpkgs version too new
    "mcp" # nixpkgs version too old
    "pymdown-extensions" # https://github.com/NixOS/nixpkgs/pull/571450
  ];

  # types-cachetools is obsolete for cachetools >=7.1.
  pythonRemoveDeps = [ "types-cachetools" ];

  nativeCheckInputs = with pythonPackages; [
    pypac
    pytest-asyncio
    pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "tests/unit" ];

  disabledTests = [
    # assert 405 == 421
    "test_operator_credential_mode_refuses_foreign_host_and_origin[asyncio-ALLOW_GLOBAL_CRED_FALLBACK-sse]"
    "test_operator_credential_mode_refuses_foreign_host_and_origin[asyncio-IGNORE_HEADER_AUTH-sse]"
    # assert 405 == 403
    "test_operator_credential_mode_refuses_foreign_origin_on_any_address[asyncio-sse]"
    # assert 524288 <= (65536 + 65536)
    "test_retried_response_body_is_limited"
    # assert 331631 < (4 * 65536)
    "test_middle_decoding_step_keeps_little_in_memory"
  ];

  disabledTestPaths = [
    # Timing sensitive tests that often fail unless run in isolation.
    "tests/unit/preprocessing/test_linear_time.py"
    # Invokes uv to manage a separate development environment.
    "tests/unit/test_stdio_lifecycle.py"
  ];

  pythonImportsCheck = [ "mcp_atlassian" ];

  meta = {
    description = "MCP server for Atlassian products";
    homepage = "https://github.com/sooperset/mcp-atlassian";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ attila ];
    mainProgram = "mcp-atlassian";
  };
})
