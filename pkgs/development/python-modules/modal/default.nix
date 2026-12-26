{
  lib,
  buildPythonPackage,

  # build-system
  setuptools,

  # nativeBuildInputs
  grpcio-tools,
  grpclib,
  installAgentSkills,
  invoke,
  ipython,
  mypy-protobuf,
  ruff,

  # dependencies
  aiohttp,
  cbor2,
  certifi,
  click,
  protobuf,
  rich,
  synchronicity,
  toml,
  typer,
  types-certifi,
  types-toml,
  typing-extensions,
  watchfiles,

  # optional-dependencies
  # api-proxy-support:
  aiohttp-socks,
  python-socks,
  # oauth:
  pyjwt,

  # tests
  fastapi,
  fetchFromGitHub,
  flaky,
  httpx,
  mypy,
  pytest-asyncio,
  pytest-env,
  pytest-markdown-docs,
  pytest-timeout,
  pytestCheckHook,
  python-dotenv,
  six,
  tzdata,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "modal";
  version = "1.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "modal-labs";
    repo = "modal-client";
    tag = "py/v${finalAttrs.version}";
    hash = "sha256-M1UKp11S9oazCaMOzgFrdP17gze2k2ZwGGOs/bmMMik=";
  };
  sourceRoot = "${finalAttrs.src.name}/py";

  postPatch =
    # On Python 3.14 (deferred annotations), `list` resolves to the classes' own `list` methods,
    # which breaks `inv type-stubs`
    ''
      substituteInPlace modal/_workspace.py \
        --replace-fail \
          "-> list[ServiceUserInfo]:" \
          "-> builtins.list[ServiceUserInfo]:"
      substituteInPlace modal/sandbox/_sandbox.py \
        --replace-fail "import json" $'import builtins\nimport json' \
        --replace-fail "gpu: str | list[str]" "gpu: str | builtins.list[str]"

      patchShebangs protoc_plugin/plugin.py
      inv protoc
      inv type-stubs --verbose
    '';

  build-system = [
    setuptools
  ];

  nativeBuildInputs = [
    grpcio-tools
    grpclib
    installAgentSkills
    invoke
    ipython
    mypy-protobuf
    ruff
  ]
  ++ synchronicity.optional-dependencies.compile;

  dependencies = [
    aiohttp
    cbor2
    certifi
    click
    grpclib
    protobuf
    rich
    synchronicity
    toml
    typer
    types-certifi
    types-toml
    typing-extensions
    watchfiles
  ];

  optional-dependencies = {
    api-proxy-support = [
      aiohttp-socks
      python-socks
    ];
    oauth = [
      pyjwt
    ]
    ++ pyjwt.passthru.optional-dependencies.crypto;
  };

  nativeCheckInputs = [
    fastapi
    flaky
    httpx
    mypy
    pytest-asyncio
    pytest-env
    pytest-markdown-docs
    pytest-timeout
    pytestCheckHook
    python-dotenv
    six
    tzdata
    versionCheckHook
  ]
  ++ (lib.concatAttrValues finalAttrs.passthru.optional-dependencies);

  preInstall = ''
    rm -rf build/lib/modal/skills
  '';

  disabledTestPaths = [
    # Fail due to not finding /bin/bash
    "test/app_composition_test.py"
    "test/cli_shell_test.py"
    "test/cli_test.py"
    "test/container_test.py"
    "test/mounted_files_test.py"

    # Needs unpackaged pythonjsonlogger
    "test/logging_test.py"

    # Matches against error messages of a specific mypy version
    "test/static_types_test.py"

    # Fails due to "Jupyter is migrating its paths to use standard platformdirs"
    "test/notebook_test.py"

    # A yet unused nested project
    "synchronicity2/"
  ];
  disabledTests = [
    # Non-deterministic
    "test_queue_blocking_put"

    # flaky
    "test_process_fork"
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "modal" ];

  meta = {
    description = "Python client library for Modal (serverless compute provider)";
    homepage = "https://github.com/modal-labs/modal-client";
    changelog = "https://github.com/modal-labs/modal-client/blob/${finalAttrs.src.rev}/py/CHANGELOG.md";
    mainProgram = "modal";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ Kharacternyk ];
  };
})
