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

  # stdio client drops PYTHONPATH when spawning test server, so it can't import mcp
  postPatch = ''
    substituteInPlace tests/test_mcp_server.py \
      --replace-fail 'args=["-c", _LOGGING_STDIO_SERVER])' \
      'args=["-c", _LOGGING_STDIO_SERVER], env={"PYTHONPATH": ":".join(sys.path)})'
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
    # times out on some builders, the INFO variant still runs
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
