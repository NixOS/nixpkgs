{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  graphql-core,
  graphql-relay,
  pytest-asyncio,
  pytest-benchmark,
  pytest-mock,
  pytestCheckHook,
  typing-extensions,
  python-dateutil,
}:

buildPythonPackage (finalAttrs: {
  pname = "graphene";
  version = "3.4.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "graphql-python";
    repo = "graphene";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K1IGKK3nTsRBe2D/cKJ/ahnAO5xxjf4gtollzTwt1zU=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    "graphql-core"
    "python-dateutil"
  ];

  dependencies = [
    graphql-core
    graphql-relay
    python-dateutil
    typing-extensions
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
    pytest-benchmark
    pytest-mock
  ];

  disabledTestPaths = [
    "examples/"
    # Output changes and type changes trigger errors
    "graphene/tests/issues/test_1394.py::test_required_input_missing"
    "graphene/types/tests/test_decimal.py::test_bad_decimal_query"
    "graphene/types/tests/test_enum.py::test_enum_resolver_compat"
    "graphene/types/tests/test_json.py::test_jsonstring_invalid_query"
    "graphene/types/tests/test_scalar.py::TestBigInt::test_invalid_input"
    "graphene/types/tests/test_subscribe_async.py::test_subscription_with_args"
    "graphene/types/tests/test_subscribe_async.py::test_subscription"
    "graphene/types/tests/test_uuid.py::test_uuidstring_invalid_argument"
    "graphene/types/tests/test_uuid.py::test_uuidstring_invalid_query"
  ];

  pytestFlags = [ "--benchmark-disable" ];

  pythonImportsCheck = [ "graphene" ];

  meta = {
    description = "GraphQL Framework for Python";
    homepage = "https://github.com/graphql-python/graphene";
    changelog = "https://github.com/graphql-python/graphene/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sarahec ];
  };
})
