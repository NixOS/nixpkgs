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

  # optional-dependencies
  # black:
  black,
  # debug:
  pysnooper,
  # graphql:
  graphql-core,
  # http:
  httpx,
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
  email-validator,
  hypothesis,
  hypothesis-jsonschema,
  inline-snapshot,
  jsonschema,
  msgspec,
  pytest-mock,
  pytest-timeout,
  pytest-xdist,
  time-machine,
  lxml,
  trustme,
  coverage,
  covdefaults,
  gitMinimal,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "datamodel-code-generator";
  version = "0.83.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "datamodel-code-generator";
    repo = "datamodel-code-generator";
    tag = finalAttrs.version;
    hash = "sha256-70jeTU5IQG0lyT34+wKfQfF3kjglntRQxXXiklZntAk=";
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
  ];

  optional-dependencies = lib.fix (self: {
    black = [ black ];
    debug = [ pysnooper ];
    graphql = [ graphql-core ];
    http = [ httpx ];
    isort = [ isort ];
    protobuf = [ grpcio-tools ];
    ruff = [ ruff ];
    validation = [
      openapi-spec-validator
      prance
    ];
    watch = [ watchfiles ];
  });

  nativeCheckInputs = [
    email-validator
    hypothesis
    hypothesis-jsonschema
    inline-snapshot
    jsonschema
    msgspec
    pytest-mock
    pytest-timeout
    pytest-xdist
    time-machine
    lxml
    trustme
    # The following is needed to run some tests that
    # leverage coverage to check code execution.
    coverage
    covdefaults
    # Needed by tests/test_resolve_release_draft_pr_script.py
    gitMinimal
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTests = [
    # Some cases compare the runtime dump of the generated models with upstream's
    # recordings made with pydantic 2.12; pydantic 2.13 orders keys differently and
    # includes unset optional fields. The generated code itself matches.
    "test_additional_pattern_intersections"
    "test_undeclared_required and not test_undeclared_required_variants"
  ];

  disabledTestPaths = [
    # Upstream's release benchmark tooling; one test also requires node.js.
    "tests/test_build_release_benchmark_docs_script.py"
  ];

  disabledTestMarks = [
    # Performance & benchmark tests
    "benchmark"
    "perf"
  ];

  patches = [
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
  '';

  pythonImportsCheck = [ "datamodel_code_generator" ];

  meta = {
    description = "Pydantic model and dataclasses.dataclass generator for easy conversion of JSON, OpenAPI, JSON Schema, and YAML data sources";
    homepage = "https://github.com/datamodel-code-generator/datamodel-code-generator";
    changelog = "https://github.com/datamodel-code-generator/datamodel-code-generator/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tochiaha ];
    mainProgram = "datamodel-codegen";
  };
})
