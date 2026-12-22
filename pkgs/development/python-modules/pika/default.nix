{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,

  # build-system
  setuptools,

  # dependencies
  gevent,
  twisted,
  tornado,

  # tests
  packaging,
  pytest-timeout,
  pytestCheckHook,
  typing-extensions,

}:

buildPythonPackage rec {
  pname = "pika";
  version = "1.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pika";
    repo = "pika";
    tag = version;
    hash = "sha256-PEQEIQdl1Aztiho6mYLGsA3iZE+6vBOfwYCm8GBhr8g=";
  };

  nativeBuildInputs = [ setuptools ];

  propagatedBuildInputs = [
    gevent
    tornado
    twisted
  ];

  nativeCheckInputs = [
    packaging
    pytest-timeout
    pytestCheckHook
    typing-extensions
  ];

  disabledTestPaths = [
    # needs a running RabbitMQ broker
    "tests/acceptance"
    # test upstream's release and benchmark tooling, which needs git
    "tests/unit/release_sandbox_tests.py"
    "tests/unit/benchmark_prefilled_drain_tests.py::MaterializeTests"
  ];

  pythonImportsCheck = [ "pika" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/pika/pika/releases/tag/${version}";
    description = "Pure-Python implementation of the AMQP 0-9-1 protocol";
    downloadPage = "https://github.com/pika/pika";
    homepage = "https://pika.readthedocs.org";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
