{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  python,
  writableTmpDirAsHomeHook,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  fastmcp-slim_3,

  # tests
  dirty-equals,
  fastapi,
  inline-snapshot,
  opentelemetry-sdk,
  psutil,
  pytest-asyncio,
  pytest-env,
  pytest-examples,
  pytest-httpx,
  pytest-retry,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastmcp";
  version = "3.4.18";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PrefectHQ";
    repo = "fastmcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iNoXwka9GNKQ/zEQO9K2BGh3yB322JRfYwgsUtVWo0E=";
  };

  patches = [
    # Fix python 3.14 compatibility (https://github.com/PrefectHQ/fastmcp/pull/4796)
    # TODO: remove when updating to a release that includes this fix
    (fetchpatch {
      url = "https://github.com/PrefectHQ/fastmcp/commit/6be0ac8e15d35ff8f5121266855bc34c1158c9a1.patch";
      includes = [ "fastmcp_slim/fastmcp/tools/function_tool.py" ];
      hash = "sha256-7N86b5sslWLgoB2dS2Xh3JfZX3oTHeXfeSJOaWKI5b0=";
    })
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "timeout = 5" "timeout = 50"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # A rejected message request closes the SSE session on Darwin.
    # Run the allowed request first to keep both assertions independent of that behavior.
    python - <<'PY'
    from pathlib import Path

    path = Path("tests/server/http/test_sse_host_origin_protection.py")
    lines = path.read_text().splitlines()
    status = "            status = await _post_status(message_url, headers)"
    default = "            default_status = await _post_status(message_url, {})"
    index = lines.index(status)
    assert lines[index + 1] == default
    lines[index:index + 2] = [default, status]
    path.write_text("\n".join(lines) + "\n")
    PY
  '';

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    fastmcp-slim_3
  ]
  ++ fastmcp-slim_3.optional-dependencies.client
  ++ fastmcp-slim_3.optional-dependencies.server;

  optional-dependencies = {
    anthropic = fastmcp-slim_3.optional-dependencies.anthropic;
    apps = fastmcp-slim_3.optional-dependencies.apps;
    azure = fastmcp-slim_3.optional-dependencies.azure;
    code-mode = fastmcp-slim_3.optional-dependencies.code-mode;
    gemini = fastmcp-slim_3.optional-dependencies.gemini;
    openai = fastmcp-slim_3.optional-dependencies.openai;
    tasks = fastmcp-slim_3.optional-dependencies.tasks;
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
    pytest-httpx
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
  ++ finalAttrs.passthru.optional-dependencies.openai
  ++ finalAttrs.passthru.optional-dependencies.tasks
  ++ inline-snapshot.optional-dependencies.dirty-equals;

  # Some tests spawn the `fastmcp` CLI
  preCheck = ''
    export PATH="$out/bin:$PATH"
  '';

  disabledTests = [
    # requires internet
    "test_github_api_schema_performance"

    # RuntimeError: Client failed to connect: Connection closed
    "test_single_server_config_include_tags_filtering"
    "test_run_mcp_config"

    # requires uv
    "test_uv_transport"
    "test_uv_transport_module"

    # Hang forever
    "test_nested_streamable_http_server_resolves_correctly"

    # Requires prefab-ui (optional dependency)
    # https://github.com/NixOS/nixpkgs/pull/510123 adds the prefab-ui package.
    "TestPickerForm"
    "TestPrefabAppConfig"
    "test_doc_examples_quality"
    "test_run_dev_apps_with_host"
    "test_run_dev_apps_log_panel_propagation"

    # AssertionError: extra 'issuer': None field with mcp_1 1.30.0
    "test_storage_data_structure"

    # AssertionError: assert 'INFO' == 'DEBUG'
    "test_temporary_settings"

    # Subprocess-based multi-client tests fail in sandbox
    "test_multi_client"
    "test_multi_server"
    "test_server_starts_without_auth"
    "test_canonical_multi_client_with_transforms"

    # Server startup is flaky when the suite runs with pytest-xdist
    "test_unauthorized_access"

    # Timing-sensitive and flaky
    "test_medium_schema_performance"
    "test_rate_limiting_recovery_over_time"
    "test_rate_limiting_with_different_operations"
    "test_timeout"

    # TypeError: 'typing.Union' object is not callable
    "test_convert_messages_with_tool_use_content"
    "test_convert_sampling_messages_to_anthropic_messages"
    "test_convert_single_image_content_to_anthropic_message"
    "test_convert_list_content_with_image_and_text"
    "test_convert_messages_with_tool_result_content"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    # floating point error
    "test_index_retrieval[float32-quantization1-1-metric0-3]"
  ];

  disabledTestPaths = [
    # Requires prefab-ui (optional dependency)
    "tests/apps"
    "tests/test_apps_prefab.py"
    "tests/test_fastmcp_app.py"
    # Subprocess crash recovery tests are flaky in sandbox
    "tests/client/test_stdio.py"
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
