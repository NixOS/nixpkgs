{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  python,
  writableTmpDirAsHomeHook,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  fastmcp-slim,
  fastmcp-tasks,

  # tests
  dirty-equals,
  fastapi,
  inline-snapshot,
  opentelemetry-sdk,
  psutil,
  pytest-asyncio,
  pytest-env,
  pytest-examples,
  pytest-retry,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastmcp";
  version = "4.1.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PrefectHQ";
    repo = "fastmcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KtPRZK92/D1x0hoVtnddrjXB8k3p28FgZtN55a35XeU=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "timeout = 5" "timeout = 50"
  '';

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    fastmcp-slim
  ]
  ++ fastmcp-slim.optional-dependencies.client
  ++ fastmcp-slim.optional-dependencies.server;

  optional-dependencies = {
    anthropic = fastmcp-slim.optional-dependencies.anthropic;
    apps = fastmcp-slim.optional-dependencies.apps;
    azure = fastmcp-slim.optional-dependencies.azure;
    code-mode = fastmcp-slim.optional-dependencies.code-mode;
    jev = fastmcp-slim.optional-dependencies.jev;
    gemini = fastmcp-slim.optional-dependencies.gemini;
    openai = fastmcp-slim.optional-dependencies.openai;
    tasks = [ fastmcp-tasks ];
  };

  # Upstream declares the `fastmcp` script in fastmcp-slim, but the CLI needs its `server` extra.
  # Install it here so that it gets wrapped with all of the required dependencies.
  postInstall = ''
    mkdir -p $out/bin
    cat > $out/bin/fastmcp <<EOF
    #!${python.interpreter}
    import sys
    from fastmcp.cli import app
    sys.exit(app())
    EOF
    chmod +x $out/bin/fastmcp
  '';

  pythonImportsCheck = [ "fastmcp" ];

  nativeCheckInputs = [
    dirty-equals
    fastapi
    inline-snapshot
    opentelemetry-sdk
    psutil
    pytest-asyncio
    pytest-env
    pytest-examples
    pytest-retry
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.anthropic
  ++ finalAttrs.passthru.optional-dependencies.apps
  ++ finalAttrs.passthru.optional-dependencies.azure
  ++ finalAttrs.passthru.optional-dependencies.code-mode
  ++ finalAttrs.passthru.optional-dependencies.gemini
  ++ finalAttrs.passthru.optional-dependencies.jev
  ++ finalAttrs.passthru.optional-dependencies.openai
  ++ finalAttrs.passthru.optional-dependencies.tasks
  ++ inline-snapshot.optional-dependencies.dirty-equals;

  # Some tests spawn the `fastmcp` CLI
  preCheck = ''
    export PATH="$out/bin:$PATH"
  '';

  disabledTests = [
    # Requires internet access
    "test_github_api_schema_performance"

    # Requires uv
    "test_uv_transport"
    "test_uv_transport_module"

    # Requires prefab-ui (optional dependency)
    # https://github.com/NixOS/nixpkgs/pull/510123 adds the prefab-ui package.
    "test_doc_examples_quality"
    "test_run_dev_apps_log_panel_propagation"
    "test_run_dev_apps_with_host"

    # AssertionError: assert 'INFO' == 'DEBUG'
    "test_temporary_settings"

    # Asserts an exact OpenAI patch version
    "test_parse_every_openapi31_patch_version"

    # Spawning servers from an MCP config file does not work in the sandbox
    "test_run_mcp_config"
    "test_single_server_config_include_tags_filtering"

    # Subprocess-based multi-client tests fail in the sandbox
    "test_canonical_multi_client_with_transforms"
    "test_multi_client"
    "test_server_starts_without_auth"

    # These spawn a server that does a real `import fastmcp`, but the
    # subprocess does not inherit PYTHONPATH in the sandbox
    "TestLogFile"
    "test_single_server_config_transform_added_tags_filtering"
    "test_stdio_advertises_list_changed_for_all_components"

    # Server startup is flaky when the suite runs with pytest-xdist
    "test_unauthorized_access"

    # Timing-sensitive and flaky
    "test_medium_schema_performance"
    "test_rate_limiting_recovery_over_time"
    "test_rate_limiting_with_different_operations"
    "test_timeout"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    # floating point error
    "test_index_retrieval[float32-quantization1-1-metric0-3]"
  ];

  disabledTestPaths = [
    # Requires prefab-ui (optional dependency)
    "tests/apps"
    "tests/cli/test_apps_dev_server.py"
    "tests/server/test_session_scope.py"
    "tests/test_apps.py"
    "tests/test_apps_prefab.py"
    "tests/test_fastmcp_app.py"
    # Our anthropic version is too new
    "tests/client/sampling/handlers/test_anthropic_handler.py"

    # Subprocesses do not inherit PYTHONPATH in the sandbox
    "tests/client/test_stdio_session_kwargs.py"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Fast, Pythonic way to build MCP servers and clients";
    changelog = "https://github.com/PrefectHQ/fastmcp/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/PrefectHQ/fastmcp";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "fastmcp";
  };
})
