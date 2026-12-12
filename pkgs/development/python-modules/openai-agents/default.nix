{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  griffelib,
  mcp,
  openai,
  pydantic,
  requests,
  typing-extensions,
  websockets,

  # optional-dependencies
  # voice:
  numpy,
  # viz:
  graphviz,
  # litellm:
  litellm,
  aiohttp,
  filelock,
  # sqlalchemy:
  sqlalchemy,
  asyncpg,
  # encrypt:
  cryptography,
  # redis:
  redis,
  # mongodb:
  pymongo,
  # docker:
  docker,
  # e2b:
  e2b,
  e2b-code-interpreter,
  h2,
  protobuf,
  pygments,
  # modal:
  modal,
  cbor2,
  # s3:
  boto3,
  # temporal
  temporalio,
  textual,

  # tests
  addBinToPathHook,
  aiosqlite,
  fakeredis,
  fastapi,
  gitMinimal,
  inline-snapshot,
  pytest-asyncio,
  pytest-mock,
  pytestCheckHook,
  twilio,
}:

buildPythonPackage (finalAttrs: {
  pname = "openai-agents";
  version = "0.27.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "openai";
    repo = "openai-agents-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2bc0Uv87feodaYWSZ/EAxy3s4suBYZ+eoKtLp9wlvis=";
  };

  build-system = [ hatchling ];

  pythonRelaxDeps = [
    "urllib3"
  ];
  dependencies = [
    griffelib
    mcp
    openai
    pydantic
    requests
    typing-extensions
    websockets
  ];

  optional-dependencies = {
    voice = [
      numpy
      websockets
    ];
    viz = [ graphviz ];
    litellm = [
      litellm
      aiohttp
      filelock
    ];
    # any-llm = [
    #  any-llm-sdk
    #  pygments
    # ];
    realtime = [ websockets ];
    sqlalchemy = [
      sqlalchemy
      asyncpg
    ]
    ++ sqlalchemy.optional-dependencies.asyncio;
    encrypt = [ cryptography ];
    redis = [ redis ];
    # dapr = [
    #   dapr
    #   grpcio
    #   aiohttp
    #   protobuf
    # ];
    mongodb = [ pymongo ];
    docker = [ docker ];
    # blaxel = [
    #   blaxel
    #   aiohttp
    # ];
    # daytona = [
    #   daytona
    #   aiohttp
    #   protobuf
    # ];
    cloudflare = [ aiohttp ];
    e2b = [
      e2b
      e2b-code-interpreter
      h2
      protobuf
      pygments
    ];
    modal = [
      modal
      aiohttp
      cbor2
      h2
      protobuf
      pygments
    ];
    # vercel = [
    #   vercel-sandbox
    #   cbor2
    # ];
    s3 = [ boto3 ];
    temporal = [
      temporalio
      textual
      protobuf
      pygments
    ];
  };

  pythonImportsCheck = [ "agents" ];

  nativeCheckInputs = [
    addBinToPathHook
    aiosqlite
    fakeredis
    fastapi
    gitMinimal
    inline-snapshot
    pytest-asyncio
    pytest-mock
    pytestCheckHook
    twilio
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # Some tests run the helper scripts from .github/scripts/
  postPatch = ''
    patchShebangs .github/scripts
  '';

  preCheck = ''
    export CI=0
  '';

  disabledTestMarks = lib.optionals stdenv.hostPlatform.isDarwin [
    # sandbox-exec cannot be nested inside the nix sandbox
    "requires_native_macos_sandbox"
  ];

  disabledTestPaths = [
    # Tests the docs translation script, requires mkdocs & co.
    "tests/docs/test_translate_docs.py"

    # Missing dependency: vercel-sandbox
    "tests/extensions/sandbox/test_vercel_provider_contract.py"

    # MCPError: Connection closed (stdio test server fails to start)
    "tests/mcp/test_mcp_pagination_integration.py"

    # Tests generate stub scripts using `#!/usr/bin/env` which is absent from the sandbox
    "tests/test_asyncio_stability_command.py"

    # Tests look for traceback frames in src/agents, but we test the installed package
    "tests/test_error_logging_redaction.py"
  ];

  disabledTests = [
    # Same as above: traceback frames are looked up in src/agents
    "test_async_realtime_handoff_detaches_session_from_redacted_error_traceback"
    "test_synchronous_realtime_handoff_clears_redacted_error_traceback"
    "test_synchronous_realtime_handoff_preserves_diagnostic_traceback_locals"

    # cache_write_tokens_details field absent (requires a more recent openai)
    "test_any_llm_chat_stream_populates_span_before_yielding_completed"
    "test_any_llm_chat_stream_preserves_trace_data_at_completed"
    "test_external_clear_resets_stale_branch_before_default_reads"
    "test_get_response_creates_trace"
    "test_get_response_span_exports_usage"
    "test_non_data_tracing_preserves_response_id_without_response"
    "test_preserves_usage_data"
    "test_stream_non_data_tracing_preserves_response_id_without_response"
    "test_stream_response_creates_trace"
    "test_stream_response_failed_or_incomplete_terminal_event_creates_trace"
    "test_stream_span_is_populated_before_yielding_completed"
    "test_stream_span_is_recorded_for_a_consumer_that_stops_at_the_terminal_event"
    "test_usage_serialization_preserves_cache_write_tokens"
    "test_usage_snapshot_delta_and_span_preserve_cache_write_tokens"

    # ModuleNotFoundError: No module named 'temporalio.openai_agents'
    "test_local_temporal_entrypoint_refuses_auto_mode"

    # AssertionError: assert 'noop' == 'local'
    "test_runner_merges_sandbox_instructions_and_tools"
    "test_runner_persists_workspace_and_tool_choice_state_across_sandbox_resume"
    "test_runner_preserves_unix_local_lifecycle_state_across_pause_and_resume"
    "test_runner_restores_all_sandbox_agents_from_run_state_across_handoffs"
    "test_runner_restores_duplicate_name_sandbox_sessions_after_json_roundtrip"
    "test_runner_restores_legacy_current_sandbox_payload_after_json_roundtrip"
    "test_runner_serializes_unique_sandbox_resume_keys_for_duplicate_agent_names"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # PermissionError: [Errno 1] Operation not permitted: '/usr/bin'
    # (the nix sandbox forbids stat-ing host paths and python<3.14's Path.is_dir() does not catch it)
    "test_unix_local_confined_exec_command_allows_common_darwin_interpreter_roots"
    "test_unix_local_confined_exec_command_omits_host_paths_removed_from_child_path"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Lightweight, powerful framework for multi-agent workflows";
    homepage = "https://github.com/openai/openai-agents-python";
    changelog = "https://github.com/openai/openai-agents-python/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.bryanhonof ];
  };
})
