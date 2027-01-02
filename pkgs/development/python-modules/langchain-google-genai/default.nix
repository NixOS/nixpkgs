{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  filetype,
  google-api-core,
  google-auth,
  google-genai,
  langchain-core,
  pydantic,

  # tests
  freezegun,
  langchain-tests,
  numpy,
  pytest-asyncio,
  pytest-mock,
  pytestCheckHook,
  syrupy,

  # passthru
  gitUpdater,
}:

buildPythonPackage (finalAttrs: {
  pname = "langchain-google-genai";
  version = "4.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "langchain-ai";
    repo = "langchain-google";
    tag = "libs/genai/v${finalAttrs.version}";
    hash = "sha256-bL88zeT8lvAPxBr2zD9bFxfMt0UcLvxB1C9NTRKvCIw=";
  };

  sourceRoot = "${finalAttrs.src.name}/libs/genai";

  build-system = [ hatchling ];

  # Relax overly-tight pins
  pythonRelaxDeps = [
    "google-genai"
    "langchain-core"
  ];

  dependencies = [
    filetype
    google-api-core
    google-auth
    google-genai
    langchain-core
    pydantic
  ];

  nativeCheckInputs = [
    freezegun
    langchain-tests
    numpy
    pytest-asyncio
    pytest-mock
    pytestCheckHook
    syrupy
  ];

  enabledTestPaths = [ "tests/unit_tests" ];

  disabledTests = [
    # Fails when langchain-core gets ahead of this package
    "test_serdes"
    "test_serialize"
    # pydantic_core._pydantic_core.ValidationError: 1 validation error for GenerateContentResponse
    # extra inputs are not permitted
    "test_grounding_metadata_to_citations_conversion"
    # Assert None is not None
    "test_httpx2_and_timeout_error_classification_and_scoped_client"
  ];

  disabledTestPaths = [
    # AssertionError: assert {'google_maps...s': None, ...} == {'google_maps...a'...
    # https://github.com/langchain-ai/langchain-google/issues/1791
    "tests/unit_tests/test_chat_models.py::test_response_to_result_grounding_metadata"

    # E   AttributeError: type object 'ThinkingLevel' has no attribute 'XHIGH'. Did you mean: 'HIGH'?
    # Expects google-genai>=3.7.0
    "tests/unit_tests/test_chat_models.py"
    "tests/unit_tests/test_interactions_request_response.py::test_interactions_xhigh_thinking_level_supported_and_fallback"

    # pydantic_core._pydantic_core.ValidationError
    "tests/unit_tests/test_interactions_request_response.py::test_mid_conversation_system_input_on_wire"
    "tests/unit_tests/test_interactions_request_response.py::test_tool_only_system_input_can_follow_an_explicit_interaction_id"
    "tests/unit_tests/test_interactions_request_response.py::test_stateless_system_input_replays_during_later_tool_loop"
  ];

  pythonImportsCheck = [ "langchain_google_genai" ];

  passthru = {
    # python updater script sets the wrong tag
    skipBulkUpdate = true;
    updateScript = gitUpdater {
      rev-prefix = "libs/genai/v";
      ignoredVersions = "a|b|dev|rc";
    };
  };

  meta = {
    changelog = "https://github.com/langchain-ai/langchain-google/releases/tag/${finalAttrs.src.tag}";
    description = "LangChain integrations for Google Gemini";
    homepage = "https://github.com/langchain-ai/langchain-google/tree/main/libs/genai";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      eu90h
      sarahec
    ];
  };
})
