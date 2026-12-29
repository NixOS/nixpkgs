{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  amazon-ion,
  python-dateutil,
  requests,

  # tests
  pytest-mock,
  pytestCheckHook,
  requests-mock,
}:

buildPythonPackage (finalAttrs: {
  pname = "kestra";
  version = "2.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kestra-io";
    repo = "libs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eb17VxGsGCgoZgFflUYt0MSxbZQDB4WDfpj5RyfvFb0=";
  };

  sourceRoot = "${finalAttrs.src.name}/python";

  # setup.py reads the version from the environment (defaults to 0.0.0)
  env.VERSION = finalAttrs.version;

  build-system = [ setuptools ];

  dependencies = [
    amazon-ion
    python-dateutil
    requests
  ];

  pythonImportsCheck = [ "kestra" ];

  nativeCheckInputs = [
    pytest-mock
    pytestCheckHook
    requests-mock
  ];

  meta = {
    description = "Infinitely scalable orchestration and scheduling platform, creating, running, scheduling, and monitoring millions of complex pipelines";
    homepage = "https://github.com/kestra-io/libs";
    changelog = "https://github.com/kestra-io/kestra/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ DataHearth ];
  };
})
