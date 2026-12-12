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

buildPythonPackage (finalAttrs: {
  pname = "datamodel-code-generator";
  version = "0.108.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "datamodel-code-generator";
    repo = "datamodel-code-generator";
    tag = finalAttrs.version;
    hash = "sha256-pxui/Ix8mDtL2imR9zRex+JiMp5vEc+EAoTK/HQn/YM=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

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

  disabledTests = [
    # Fail with pydantic 2.13 (upstream tests with 2.14):
    # https://github.com/datamodel-code-generator/datamodel-code-generator/issues/7787
    "test_additional_pattern_intersections"
    "test_undeclared_required and not test_undeclared_required_variants"
    "test_main_literal_constraints"
    "test_main_number_constraints_on_declared_numbers"
    "test_main_unique_items_as_set_extra_items"
    "test_open_enum_base_classes"
    "test_main_openapi_discriminator_optional_literal"
    "test_main_openapi_cross_module_evaluated_alias"
    # Needs msgspec >= 0.22 for Python 3.14 deferred annotations; nixpkgs has 0.21.1
    "test_type_statement_forward_references and native_deferred and msgspec"
    # Some timing-sensitive tests may time out when the builder is under heavy load,
    # e.g. test_watch_cli_regenerates_when_a_symlinked_input_is_repointed and
    # test_watch_cli_regenerates_when_a_symlinked_input_directory_is_repointed,
    # which wait for the watcher to regenerate. They pass on a less busy host.
  ];

  disabledTestPaths = [
    # Upstream's release benchmark tooling; one test also requires node.js.
    "tests/test_build_release_benchmark_docs_script.py"
    # Fail with pydantic 2.13 (upstream tests with 2.14):
    # https://github.com/datamodel-code-generator/datamodel-code-generator/issues/7787
    "tests/main/jsonschema/test_allof_ref_siblings.py"
    "tests/model_codecs/test_backend_comparisons.py"
    "tests/api_generation/test_client_runtime.py"
    "tests/api_generation/test_fastapi_server.py"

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
    ./01-fix-tests.patch
    # The tests import inline-snapshot internals from their >= 0.37 location;
    # nixpkgs has 0.34.2, where the same objects live one module up.
    # Drop once inline-snapshot >= 0.37 reaches master (it is on staging).
    ./02-inline-snapshot-0.34.patch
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
