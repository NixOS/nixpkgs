{
  fetchFromGitHub,
  lib,
  python3Packages,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mcp-atlassian";
  version = "0.25.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sooperset";
    repo = "mcp-atlassian";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-fhLcIQlX762h15gEUJPVtEeFRiLaqu15vIlHx7YoWNM=";
  };

  build-system = with python3Packages; [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies =
    with python3Packages;
    [
      anyio
      atlassian-python-api
      beautifulsoup4
      cachetools
      click
      cryptography
      fakeredis
      fastmcp_3
      httpx
      keyring
      markdown
      markdown-to-confluence
      markdownify
      mcp_1
      pydantic
      pymdown-extensions
      python-dateutil
      python-dotenv
      requests
      starlette
      thefuzz
      trio
      truststore
      types-python-dateutil
      unidecode
      urllib3
      uvicorn
    ]
    ++ requests.optional-dependencies.socks;

  pythonRelaxDeps = [
    "fakeredis" # nixpkgs version too new
    "pymdown-extensions" # https://github.com/NixOS/nixpkgs/pull/571450
  ];

  # types-cachetools is obsolete for cachetools >=7.1.
  pythonRemoveDeps = [ "types-cachetools" ];

  nativeCheckInputs = with python3Packages; [
    jinja2
    pypac
    pytest-asyncio
    pytestCheckHook
    pyyaml
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "tests/unit" ];

  disabledTests = [
    # markdown-to-confluence >= 0.6.7 collapses soft line breaks and continuation
    # indentation into a single space rather than three spaces.
    "test_multiline_list_items_keep_inline_formatting"
    # assert 405 == 421
    "test_operator_credential_mode_refuses_foreign_host_and_origin[asyncio-ALLOW_GLOBAL_CRED_FALLBACK-sse]"
    "test_operator_credential_mode_refuses_foreign_host_and_origin[asyncio-IGNORE_HEADER_AUTH-sse]"
    # assert 405 == 403
    "test_operator_credential_mode_refuses_foreign_origin_on_any_address[asyncio-sse]"
  ];

  disabledTestPaths = [
    # Timing sensitive tests that often fail unless run in isolation.
    "tests/unit/preprocessing/test_conversion_growth.py"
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
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
