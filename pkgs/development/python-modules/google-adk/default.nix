{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  gitUpdater,

  # build-system
  flit-core_3,

  # dependencies
  aiosqlite,
  authlib,
  click,
  cryptography,
  fastapi,
  google-auth,
  google-genai,
  graphviz,
  httpx,
  jsonschema,
  opentelemetry-api,
  opentelemetry-sdk,
  packaging,
  pydantic,
  python-dotenv,
  python-multipart,
  pyyaml,
  requests,
  starlette,
  tenacity,
  typing-extensions,
  uvicorn,
  watchdog,
  websockets,

  # optional-dependencies
  gepa,
  google-cloud-aiplatform,
  google-cloud-texttospeech,
  jinja2,
  nltk,
  openpyxl,
  pandas,
  rouge-score,
  tabulate,
  xlrd,

  # tests
  a2a-sdk,
  absl-py,
  aiohttp,
  anthropic,
  anyio,
  beautifulsoup4,
  docker,
  e2b,
  fsspec,
  google-api-core,
  google-api-python-client,
  google-cloud-bigquery,
  google-cloud-bigquery-storage,
  google-cloud-bigtable,
  google-cloud-firestore,
  google-cloud-pubsub,
  google-cloud-resource-manager,
  google-cloud-secret-manager,
  google-cloud-spanner,
  google-cloud-speech,
  google-cloud-storage,
  hypothesis,
  langchain-core,
  langgraph,
  litellm,
  llama-index-core,
  llama-index-embeddings-google-genai,
  lxml,
  mcp,
  oci,
  openai,
  opentelemetry-exporter-otlp-proto-http,
  opentelemetry-instrumentation-grpc,
  opentelemetry-instrumentation-httpx,
  opentelemetry-resourcedetector-gcp,
  pyarrow,
  pytest-asyncio,
  pytest-mock,
  pytest-xdist,
  pytestCheckHook,
  python-dateutil,
  slack-bolt,
  sqlalchemy,
}:

buildPythonPackage (finalAttrs: {
  pname = "google-adk";
  version = "2.17.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "google";
    repo = "adk-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3vPKH/Xn6AXOl2w87oas0aQ/REoZ5v4jxfy8asjfW9E=";
  };

  build-system = [ flit-core_3 ];

  pythonRelaxDeps = [
    "websockets"
    "google-genai"
  ];

  dependencies = [
    aiosqlite
    authlib
    click
    cryptography
    fastapi
    google-auth
    google-genai
    graphviz
    httpx
    jsonschema
    opentelemetry-api
    opentelemetry-sdk
    packaging
    pydantic
    python-dotenv
    python-multipart
    pyyaml
    requests
    starlette
    tenacity
    typing-extensions
    uvicorn
    watchdog
    websockets
  ]
  ++ google-auth.optional-dependencies.pyopenssl;

  optional-dependencies = {
    eval = [
      gepa
      google-cloud-aiplatform
      google-cloud-texttospeech
      jinja2
      nltk
      openpyxl
      pandas
      rouge-score
      tabulate
      xlrd
    ];
  };

  nativeCheckInputs = [
    a2a-sdk
    absl-py
    aiohttp
    anthropic
    anyio
    beautifulsoup4
    docker
    e2b
    fsspec
    google-api-core
    google-api-python-client
    google-cloud-bigquery
    google-cloud-bigquery-storage
    google-cloud-bigtable
    google-cloud-firestore
    google-cloud-pubsub
    google-cloud-resource-manager
    google-cloud-secret-manager
    google-cloud-spanner
    google-cloud-speech
    google-cloud-storage
    hypothesis
    langchain-core
    langgraph
    litellm
    llama-index-core
    llama-index-embeddings-google-genai
    lxml
    mcp
    oci
    openai
    opentelemetry-exporter-otlp-proto-http
    opentelemetry-instrumentation-grpc
    opentelemetry-instrumentation-httpx
    opentelemetry-resourcedetector-gcp
    pyarrow
    pytest-asyncio
    pytest-mock
    pytest-xdist
    pytestCheckHook
    python-dateutil
    slack-bolt
    sqlalchemy
  ]
  ++ finalAttrs.passthru.optional-dependencies.eval;

  # integration/ and remote/ need network access and credentials
  enabledTestPaths = [ "tests/unittests" ];

  disabledTestPaths = [
    # optional dependencies not packaged in nixpkgs
    # google-antigravity
    "tests/unittests/labs/antigravity"
    # google-cloud-agentidentitycredentials
    "tests/unittests/integrations/agent_identity"
    "tests/unittests/integrations/agent_registry"
    # google-cloud-dataplex
    "tests/unittests/integrations/bigquery/test_bigquery_client.py"
    "tests/unittests/integrations/bigquery/test_bigquery_search_tool.py"
    # google-cloud-discoveryengine
    "tests/unittests/integrations/discovery_engine"
    "tests/unittests/agents/test_llm_agent_fields.py"
    "tests/unittests/tools/test_discovery_engine_search_tool.py"
    # google-cloud-eventarc-publishing
    "tests/unittests/integrations/eventarc"
    # google-cloud-modelarmor
    "tests/unittests/integrations/model_armor"
    # daytona, opensandbox
    "tests/unittests/integrations/daytona"
    "tests/unittests/integrations/opensandbox"
    # opentelemetry-instrumentation-google-genai
    "tests/unittests/telemetry/test_functional.py"
    "tests/unittests/telemetry/test_genai_instrumentor_bypass.py"
    "tests/unittests/telemetry/test_node_functional.py"
    "tests/unittests/telemetry/test_semconv_conformance.py"
    "tests/unittests/telemetry/test_smoke.py"
    "tests/unittests/telemetry/test_web_ui_functional.py"
    # sample agents use unpackaged integrations
    "tests/unittests/test_samples.py"
    # k8s-agent-sandbox
    "tests/unittests/code_executors/test_gke_code_executor.py"
    # check upstream's exact dependency set and pinned release bounds
    "tests/unittests/test_import_loading.py"
    "tests/unittests/test_release_dependencies.py"
    # Requires network
    "tests/unittests/tools/retrieval/test_files_retrieval.py::TestFilesRetrieval::test_files_retrieval_with_custom_embedding"
    "tests/unittests/tools/retrieval/test_files_retrieval.py::TestFilesRetrieval::test_files_retrieval_uses_default_embedding"
    "tests/unittests/tools/retrieval/test_files_retrieval.py::TestFilesRetrieval::test_backward_compatibility"
    # litellm newer than upstream's pin (<1.106.3) reports reasoning support
    # for these models
    "tests/unittests/models/test_litellm.py::test_get_completion_inputs_ignores_unsupported_reasoning_params[minimax/MiniMax-M2.1-thinking_config2]"
    "tests/unittests/models/test_litellm.py::test_get_completion_inputs_ignores_unsupported_reasoning_params[bedrock/us-gov-east-1/claude-sonnet-4-5-20250929-v1:0-thinking_config3]"
    # Requires network
    "tests/unittests/models/test_google_llm.py"
  ];

  disabledTests = [
    # litellm installs process-wide log redaction that rewrites the key before
    # adk's own filter runs; the key still does not leak, but the message no
    # longer contains the "key=[REDACTED]" the test expects
    "test_api_key_not_in_httpx_request_log"
    # google-cloud-iamconnectorcredentials
    "test_finalize_agent_identity_credentials"
    # google-cloud-discoveryengine
    "test_detect_error_discovery_engine_search_tool"
    # opentelemetry-instrumentation-google-genai
    "test_use_extra_generate_content_attributes"
    # sqlalchemy-spanner
    "test_load_dialect_impl_spanner"
  ];

  pythonImportsCheck = [ "google.adk" ];

  __darwinAllowLocalNetworking = true;

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
    updateScript = gitUpdater { rev-prefix = "v"; };
  };

  meta = {
    description = "Google Agent Development Kit (ADK)";
    longDescription = ''
      An open-source, code-first Python toolkit for building, evaluating,
      and deploying sophisticated AI agents with flexibility and control.
    '';
    homepage = "https://github.com/google/adk-python";
    changelog = "https://github.com/google/adk-python/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.dshatz ];
  };
})
