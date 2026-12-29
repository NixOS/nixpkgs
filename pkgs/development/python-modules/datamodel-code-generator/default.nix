{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  argcomplete,
  genson,
  inflect,
  jinja2,
  packaging,
  pydantic,
  pyyaml,
  typing-extensions,

  # optional-dependencies
  # black:
  black,
  # debug:
  pysnooper,
  # graphql:
  graphql-core,
  # http:
  certifi,
  httpx,
  # httpx2:
  httpx2,
  # isort
  isort,
  # protobuf:
  grpcio-tools,
  # ruff:
  ruff,
  # validation:
  openapi-spec-validator,
  prance,
  # watch:
  watchfiles,

  # tests
  cryptography,
  email-validator,
  hypothesis,
  hypothesis-jsonschema,
  inline-snapshot,
  jsonschema,
  msgspec,
  pytest-mock,
  pytest-timeout,
  pytest-xdist,
  python-ulid,
  time-machine,
  lxml,
  trustme,
  coverage,
  covdefaults,
  openssl,
  # tests: upstream's `client` and `fastapi` dependency groups
  fastapi,
  mcp,
  python-multipart,
  uvicorn,
  websockets,
  pytestCheckHook,
}:

let
  # For the conformance tests, which validate the suite's instances with the models generated
  # from its schemas. The commit is the one that tests/main/payload_validation/json_schema_suite.py pins.
  json-schema-test-suite = fetchFromGitHub {
    owner = "json-schema-org";
    repo = "JSON-Schema-Test-Suite";
    rev = "fe8c2f0de2041943975932b6bf4bd882625b6cfb";
    hash = "sha256-5lrCvK3JPrnEq56z+LpxTGXkskkWy4v3jM6C52RvjpM=";
  };
in
buildPythonPackage (finalAttrs: {
  pname = "datamodel-code-generator";
  version = "0.116.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "datamodel-code-generator";
    repo = "datamodel-code-generator";
    tag = finalAttrs.version;
    hash = "sha256-Iia9/MbKBvfDuCoBShh/J/r0LqqMvRhDs7yYhI/ag78=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  # Upstream caps isort below 9, but the tests that format with it pass with isort 9
  pythonRelaxDeps = [ "isort" ];

  dependencies = [
    argcomplete
    black
    genson
    inflect
    isort
    jinja2
    packaging
    pydantic
    pyyaml
    typing-extensions
  ];

  optional-dependencies = lib.fix (self: {
    argcomplete = [ argcomplete ];
    black = [ black ];
    debug = [ pysnooper ];
    genson = [ genson ];
    graphql = [ graphql-core ];
    http = [
      certifi
      httpx
    ];
    httpx2 = [ httpx2 ];
    isort = [ isort ];
    jinja2 = [ jinja2 ];
    protobuf = [ grpcio-tools ];
    ruff = [ ruff ];
    validation = [
      certifi
      openapi-spec-validator
      prance
    ];
    watch = [ watchfiles ];
  });

  nativeCheckInputs = [
    cryptography
    email-validator
    hypothesis
    hypothesis-jsonschema
    inline-snapshot
    jsonschema
    msgspec
    pytest-mock
    pytest-timeout
    pytest-xdist
    python-ulid
    time-machine
    lxml
    trustme
    # The following is needed to run some tests that
    # leverage coverage to check code execution.
    coverage
    covdefaults
    # Needed by tests/test_http_https.py to hash a CA directory
    openssl
    # Upstream's `client` and `fastapi` dependency groups, needed by tests/api_generation/
    fastapi
    mcp
    python-multipart
    uvicorn
    websockets
    pytestCheckHook
  ]
  ++ httpx2.optional-dependencies.http2
  ++ httpx2.optional-dependencies.ws
  ++ jsonschema.optional-dependencies.format-nongpl
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # NOTE: Some timing-sensitive tests may time out when the builder is under heavy load,
  # e.g. test_watch_cli_regenerates_when_a_symlinked_input_is_repointed and
  # test_watch_cli_regenerates_when_a_symlinked_input_directory_is_repointed,
  # which wait for the watcher to regenerate. They pass on a less busy host.
  disabledTestPaths = [
    # Upstream's release benchmark tooling; one test also requires node.js.
    "tests/test_build_release_benchmark_docs_script.py"
    # Fail with fastapi 0.162 (upstream tests with 0.141):
    # fastapi answers some invalid requests differently, e.g. a missing body fails as the type of the model
    "tests/api_generation/test_fastapi_server.py::test_fastapi_server[forms]"
    "tests/api_generation/test_fastapi_server.py::test_fastapi_server[nullable]"
    "tests/api_generation/test_fastapi_server.py::test_fastapi_server[nullable-3-0]"
    "tests/api_generation/test_fastapi_server.py::test_fastapi_server[nullable-alias]"
    "tests/api_generation/test_fastapi_server.py::test_fastapi_server[nullable-force-optional]"
    # the test's own application passes `root_path` to FastAPI, which fastapi deprecates
    "tests/api_generation/test_fastapi_server.py::test_fastapi_openapi[own-applications]"

    # The rest test upstream's development tooling, not the package:
    # scripts/ (docs builders, release, changelog and CI helpers), which is not installed
    "tests/test_*_script.py"
    # documentation, and the docs of the bundled agent skill
    "tests/test_docs_*.py"
    "tests/cli_doc"
    "tests/skills"
    # release workflow and change records
    "tests/test_change_records.py"
    "tests/test_release_draft_workflow.py"
    "tests/test_repository_transfer.py"
    "tests/main/test_shape_compositions.py::test_a_seeded_difference_is_found_unless_a_record_covers_it"
    "tests/main/test_shape_compositions.py::test_a_run_refuses_what_the_gate_would_fail"
    "tests/main/test_shape_compositions.py::test_a_run_refuses_a_selector_that_names_an_unreleased_option"
    "tests/main/test_shape_compositions.py::test_an_identity_run_that_compared_nothing_fails"
    # CI, pre-commit and source-tree checks
    "tests/test_ci_workflow.py"
    "tests/test_checks_are_run.py"
    "tests/test_pre_commit_hooks.py"
    "tests/test_source_model.py"
    "tests/test_source_rules.py"
    "tests/test_architecture_boundaries.py"
    "tests/test_decision_homes.py"
    "tests/test_legacy_rows.py"
    "tests/test_package_metadata.py"
    "tests/parser/test_generation_store_usage.py"
    # self-tests of the test suite's own helpers
    "tests/test_assert_helper_usage.py"
    "tests/test_conftest_helpers.py"
    "tests/test_capabilities.py"
    "tests/checks/test_checks.py"
    "tests/test_generated_import_closure.py"
    # memory measurement tooling
    "tests/main/test_memory.py"
  ];

  disabledTestMarks = [
    # Performance & benchmark tests
    "benchmark"
    "perf"
  ];

  patches = [
    # Subprocesses of the tests replace PYTHONPATH or ignore it (`python -I`),
    # but it is where nixpkgs puts the dependencies.
    ./01-fix-tests.patch
  ];

  # Some of the tests use localhost networking.
  __darwinAllowLocalNetworking = true;

  # The tests are run with the builtin formatter, which is not the default, as it is done in the upstream.
  # https://github.com/datamodel-code-generator/datamodel-code-generator/blob/34f144ff3569ef7525c1718a5d818841ed2cc43a/tox.ini#L135
  preCheck = ''
    export DATAMODEL_CODE_GENERATOR_TEST_DEFAULT_FORMATTER=builtin
    export DATAMODEL_CODE_GENERATOR_EXPECTED_HTTP_BACKEND=httpx
    # nixpkgs' OpenSSL reads NIX_SSL_CERT_FILE before SSL_CERT_FILE, which the HTTPS tests set to their own CA.
    unset NIX_SSL_CERT_FILE
    # Enables the JSON-Schema-Test-Suite conformance tests, on every draft as in upstream's scheduled CI
    export JSON_SCHEMA_TEST_SUITE_PATH=${json-schema-test-suite}
    export DCG_JSON_SCHEMA_SUITE_DRAFTS=all
  '';

  pythonImportsCheck = [ "datamodel_code_generator" ];

  meta = {
    description = "Pydantic model and dataclasses.dataclass generator for easy conversion of JSON, OpenAPI, JSON Schema, and YAML data sources";
    homepage = "https://github.com/datamodel-code-generator/datamodel-code-generator";
    changelog = "https://github.com/datamodel-code-generator/datamodel-code-generator/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      ilovelinux
      tochiaha
    ];
    mainProgram = "datamodel-codegen";
  };
})
