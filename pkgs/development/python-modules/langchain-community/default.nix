{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonAtLeast,

  # build-system
  hatchling,

  # dependencies
  aiohttp,
  httpx-sse,
  langchain-classic,
  langchain-core,
  langsmith,
  numpy,
  pydantic-settings,
  pyyaml,
  requests,
  sqlalchemy,
  tenacity,

  # tests
  blockbuster,
  langchain-tests,
  lark,
  mypy-extensions,
  pandas,
  pytest-asyncio,
  pytest-mock,
  pytestCheckHook,
  requests-mock,
  responses,
  syrupy,
  toml,

  # passthru
  gitUpdater,
}:

buildPythonPackage (finalAttrs: {
  pname = "langchain-community";
  version = "0.4.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "langchain-ai";
    repo = "langchain-community";
    tag = "libs/community/v${finalAttrs.version}";
    hash = "sha256-I9xULsg+tlXM3Brh6Xa5xvFENx8zn4FRZ1/evNEh8UY=";
  };

  sourceRoot = "${finalAttrs.src.name}/libs/community";

  build-system = [ hatchling ];

  # Only needed for mixed python 3.12/3.13 builds
  pythonRelaxDeps = [
    "langchain-core"
    "numpy"
  ];

  dependencies = [
    aiohttp
    httpx-sse
    langchain-classic
    langchain-core
    langsmith
    numpy
    pydantic-settings
    pyyaml
    requests
    sqlalchemy
    tenacity
  ];

  pythonImportsCheck = [ "langchain_community" ];

  nativeCheckInputs = [
    blockbuster
    langchain-tests
    lark
    mypy-extensions
    pandas
    pytest-asyncio
    pytest-mock
    pytestCheckHook
    requests-mock
    responses
    syrupy
    toml
  ];

  enabledTestPaths = [
    "tests/unit_tests"
  ];

  __darwinAllowLocalNetworking = true;

  disabledTests = [
    # requires bs4, aka BeautifulSoup
    "test_importable_all"
    # flaky
    "test_llm_caching"
    "test_llm_caching_async"
    # cache lookup misses and returns the uncached response
    "test_chat_model_caching"
    "test_chat_model_caching_async"
    "test_chat_model_caching_params"
    "test_chat_model_caching_params_async"
    # Triggered by https://github.com/Mause/duckdb_engine/issues/1379
    "test_table_info"
    "test_sql_database_run"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # AttributeError: module 'ast' has no attribute 'Str'
    # https://github.com/langchain-ai/langchain-community/issues/492
    "test_no_dynamic__all__"
  ];

  disabledTestPaths = [
    # depends on Pydantic v1 notations, will not load
    "tests/unit_tests/document_loaders/test_gitbook.py"
    # pytest.PytestRemovedIn9Warning: Marks applied to fixtures have no effect
    # https://docs.pytest.org/en/stable/deprecations.html#applying-a-mark-to-a-fixture-function
    "tests/unit_tests/document_loaders/test_hugging_face.py"
    "tests/unit_tests/indexes/test_sql_record_manager.py"
  ];

  passthru.updateScript = gitUpdater {
    rev-prefix = "libs/community/v";
    ignoredVersions = "a|b|dev|rc";
  };

  meta = {
    description = "Community contributed LangChain integrations";
    homepage = "https://github.com/langchain-ai/langchain-community";
    changelog = "https://github.com/langchain-ai/langchain-community/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      natsukium
      sarahec
    ];
  };
})
