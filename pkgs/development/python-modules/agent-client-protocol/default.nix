{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  pdm-backend,

  # dependencies
  pydantic,
  pydantic-core,

  # optional-dependencies
  httpx2,
  logfire-sdk,
  opentelemetry-sdk,
  starlette,
  websockets,

  # tests
  pytest-asyncio,
  pytestCheckHook,
  uvicorn,
}:

buildPythonPackage (finalAttrs: {
  pname = "agent-client-protocol";
  version = "1.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "agentclientprotocol";
    repo = "python-sdk";
    tag = finalAttrs.version;
    hash = "sha256-WjLtdoX/VoYOV8owDrM3xaHnEHeXXPVJ+LFSiWzIRHQ=";
  };

  build-system = [
    pdm-backend
  ];

  postPatch =
    # pyproject.toml still says 0.12.1
    ''
      substituteInPlace pyproject.toml \
        --replace-fail \
          'version = "0.12.1"' \
          'version = "${finalAttrs.version}"'
    ''
    # Keep the Nix dependencies available to subprocesses as well as the source tree
    + ''
      substituteInPlace tests/test_reentrant_shutdown.py \
        --replace-fail \
          '"PYTHONPATH": str(Path(__file__).resolve().parents[1] / "src")' \
          '"PYTHONPATH": os.pathsep.join([str(Path(__file__).resolve().parents[1] / "src"), os.environ.get("PYTHONPATH", "")])'
    ''
    # spawn_stdio_transport trims the environment, dropping Nix's PYTHONPATH
    + ''
      substituteInPlace tests/real_user/test_stdio_shutdown.py \
        --replace-fail \
          'import json' \
          $'import json\nimport os' \
        --replace-fail \
          '        str(blocking),' \
          $'        str(blocking),\n        env={"PYTHONPATH": os.environ.get("PYTHONPATH", "")},'
    '';

  dependencies = [
    pydantic
    pydantic-core
  ];

  optional-dependencies = {
    http = [
      httpx2
      starlette
      websockets
    ]
    ++ httpx2.optional-dependencies.http2;
    logfire = [
      logfire-sdk
      opentelemetry-sdk
    ];
  };

  pythonImportsCheck = [ "acp" ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
    uvicorn
  ]
  ++ finalAttrs.passthru.optional-dependencies.http;

  disabledTests = [
    # Agent subprocess cannot complete in the sandbox.
    "test_spawn_agent_process_roundtrip"
  ];

  disabledTestPaths = [
    # Tests the schema code generator (requires datamodel-code-generator)
    "tests/test_gen_all.py"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Python SDK for ACP clients and agents";
    homepage = "https://github.com/agentclientprotocol/python-sdk";
    changelog = "https://github.com/agentclientprotocol/python-sdk/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
