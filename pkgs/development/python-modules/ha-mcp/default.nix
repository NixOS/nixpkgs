{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  uv-build,
  anyio,
  authlib,
  bash,
  certifi,
  cryptography,
  cyclopts,
  exceptiongroup,
  gitMinimal,
  griffelib,
  home-assistant,
  httpx,
  httpx2,
  joserfc,
  jsonref,
  jsonschema,
  jsonschema-path,
  openapi-pydantic,
  opentelemetry-api,
  packaging,
  platformdirs,
  probatio,
  psutil,
  py-key-value-aio,
  pydantic,
  pydantic-monty,
  pydantic-settings,
  pyjwt,
  pyperclip,
  pytest-asyncio,
  pytest-timeout,
  pytest-xdist,
  pytest9_1CheckHook,
  python-dotenv,
  python-multipart,
  pyyaml,
  quickjs,
  rich,
  ruamel-yaml,
  sse-starlette,
  starlette,
  testcontainers,
  truststore,
  typing-extensions,
  typing-inspection,
  tzdata,
  uncalled-for,
  uvicorn,
  voluptuous,
  watchfiles,
  websockets,
  nix-update-script,
  email-validator,
  ulid-transform,
}:

buildPythonPackage (finalAttrs: {
  pname = "ha-mcp";
  version = "10.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "homeassistant-ai";
    repo = "ha-mcp";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-fer1gMJKpwUCrM1aCdRZ6JOB8H5ekdoPqQeKbH/V4qQ=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build==0.13.8" "uv_build"
  '';

  build-system = [
    uv-build
  ];

  pythonRelaxDeps = true;

  dependencies = [
    anyio
    authlib
    certifi
    cryptography
    cyclopts
    exceptiongroup
    griffelib
    httpx
    httpx2
    joserfc
    jsonref
    jsonschema
    jsonschema-path
    openapi-pydantic
    opentelemetry-api
    packaging
    platformdirs
    psutil
    pydantic
    pydantic-monty
    pydantic-settings
    py-key-value-aio
    pyjwt
    pyperclip
    python-dotenv
    python-multipart
    pyyaml
    rich
    sse-starlette
    starlette
    truststore
    typing-extensions
    typing-inspection
    tzdata
    uncalled-for
    uvicorn
    watchfiles
    email-validator
    ulid-transform
  ]
  ++ py-key-value-aio.optional-dependencies.filetree
  ++ py-key-value-aio.optional-dependencies.keyring
  ++ py-key-value-aio.optional-dependencies.memory
  ++ httpx.optional-dependencies.socks;

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    bash
    gitMinimal
    httpx
    probatio
    pytest-asyncio
    pytest-timeout
    pytest-xdist
    # pytest 9.2's __dict__ lookup breaks _CommandSurface monkeypatch teardown:
    # https://github.com/pytest-dev/pytest/pull/14969
    pytest9_1CheckHook
    quickjs
    ruamel-yaml
    testcontainers
    voluptuous
    websockets
  ];

  pytestFlags = [
    "tests/src/unit/"
  ];
  doCheck = false;

  disabledTestPaths = [
    # requires internet
    "tests/src/unit/ci/test_agent_docs_structure.py::test_tracked_markdown_local_links_resolve"
    "tests/src/unit/e2e_harness/test_e2e_boot_knobs.py"
    "tests/src/unit/ci/test_ha_release_inputs.py"
    # Requires Codex
    "tests/src/unit/ci/test_codex_workflow_contracts.py"
    # tests changelog generation
    "tests/src/unit/test_changelog_template.py"
    # Our git repo does not match what upstream wants
    "tests/src/unit/ci/test_duplicate_code_ratchet.py::test_repository_matches_the_baseline"
    "tests/src/unit/ci/test_module_size_ratchet.py::test_repository_matches_the_baseline"
    "tests/src/unit/ci/test_supply_chain_workflow_shape.py"
    # we can trust that pytest-xdist works
    "tests/src/unit/e2e_harness/test_doomed_run.py::test_xdist_abort_retains_first_shared_fixture_failure"
    # Don't test home-assistant version requirements
    "tests/src/unit/ci/test_ha_constraint_alignment.py::TestParseRequirementLines::test_parses_names_canonically_and_skips_noise"
    # requires mcp<2
    "tests/src/unit/test_llm_api.py"
    "tests/src/unit/test_llm_tool_metadata.py::TestCoreToolMetadata"
    # requires uv
    "tests/src/unit/test_resources.py::TestWheelContents"
    # hardcodes PATH in tests
    "tests/src/unit/ci/test_mirror_sync_workflow_shape.py"
    # changes PYTHONPATH
    "tests/src/unit/ci/test_locale_parity.py"
    # error is slightly worded differently
    "tests/src/unit/oauth/test_oauth_dcr.py::test_register_rejects_deeply_nested_json_body"
    "tests/src/unit/webhook_proxy/test_webhook_proxy_oauth_unified.py::test_dcr_register_rejects_deeply_nested_json"
    # error count is lightly different
    "tests/src/unit/test_bulk_device_control.py::TestRegisteredBulkToolCompatibility::test_mixed_schema_invalid_rows_are_reported_without_aborting"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # binding a port that is already in use succeeds on darwin
    "tests/src/unit/test_embedded_listen.py::test_busy_port_reads_as_a_startup_exit"
    "tests/src/unit/test_listen_sockets.py::test_port_in_use_is_reported_not_skipped"
    "tests/src/unit/test_listen_sockets.py::test_port_held_on_ipv6_only_keeps_the_ipv4_listener"
    # macOS connection hints are appended after the caller's suggestions
    "tests/src/unit/test_tool_error_signaling.py::TestClassifiedGuidanceSurvivesCallerSuggestions::test_environment_guidance_comes_first[error2]"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex=^v([0-9]+\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  passthru.tests.unit = home-assistant.python3Packages.ha-mcp.overridePythonAttrs (old: {
    doCheck = true;
    nativeCheckInputs = old.nativeCheckInputs ++ [
      home-assistant.python3Packages.homeassistant
      home-assistant.python3Packages.pytest-homeassistant
    ];
  });

  pythonImportsCheck = [ "ha_mcp" ];

  meta = {
    description = "MCP server for controlling Home Assistant via natural language";
    homepage = "https://github.com/homeassistant-ai/ha-mcp";
    changelog = "https://github.com/homeassistant-ai/ha-mcp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jamiemagee ];
    mainProgram = "ha-mcp";
  };
})
