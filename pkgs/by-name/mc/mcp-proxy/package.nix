{
  lib,
  python3Packages,
  fetchFromGitHub,
  versionCheckHook,
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      mcp = final.mcp_1;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "mcp-proxy";
  version = "0.13.3";

  src = fetchFromGitHub {
    owner = "sparfenyuk";
    repo = "mcp-proxy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qOloniYy2f64iHnpJyTrhwVYWoItacpQmzwyBGE3Fbk=";
  };

  pyproject = true;

  # The stdio client passes a filtered environment to the spawned backend, which
  # drops PYTHONPATH, so `sys.executable` cannot import mcp from the test env.
  postPatch = ''
    sed -i 's/^import sys$/import os\nimport sys/' tests/test_mcp_server.py
    substituteInPlace tests/test_mcp_server.py \
      --replace-fail 'StdioServerParameters(command=sys.executable, args=["-c", _LOGGING_STDIO_SERVER])' \
      'StdioServerParameters(command=sys.executable, args=["-c", _LOGGING_STDIO_SERVER], env=dict(os.environ))'
  '';

  build-system = [ pythonPackages.setuptools ];

  dependencies = with pythonPackages; [
    anyio
    certifi
    cryptography
    httpx
    httpx-auth
    mcp
    pydantic-settings
    pyjwt
    python-multipart
    starlette
    uvicorn
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  nativeCheckInputs = with pythonPackages; [
    pytestCheckHook
    pytest-asyncio
  ];

  disabledTests = [
    # AssertionError: expected call not found.
    # Expected: mock(PromptReference(type='ref/prompt', name='name'), CompletionArgument(name='name', value='value'))
    #   Actual: mock(PromptReference(type='ref/prompt', name='name'), CompletionArgument(name='name', value='value'), None)
    "test_call_tool[server-AsyncMock]"
    "test_call_tool[proxy-AsyncMock]"
    "test_complete[server-AsyncMock]"
    "test_complete[proxy-AsyncMock]"
    # Only the DEBUG variant hits this in the build sandbox: uvicorn aborts the SSE
    # route with "Expected ASGI message 'http.response.body'" and the test then
    # runs into its internal timeout. The INFO variant asserts the same thing.
    "test_run_mcp_server_keeps_transport_secrets_out_of_logs[DEBUG-True]"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "MCP server which proxies other MCP servers from stdio to SSE or from SSE to stdio";
    homepage = "https://github.com/sparfenyuk/mcp-proxy";
    mainProgram = "mcp-proxy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keyruu ];
  };
})
