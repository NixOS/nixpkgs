{
  lib,
  buildPythonPackage,
  cryptography,
  ddt,
  fetchFromGitHub,
  pytestCheckHook,
  python-dateutil,
  requests,
  urllib3,
  requests-mock,
  requests-toolbelt,
  setuptools,
  ws4py,
}:

buildPythonPackage rec {
  pname = "pylxd";
  version = "2.4.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "canonical";
    repo = "pylxd";
    tag = version;
    hash = "sha256-q5/hYmfmXTWDNMIHF26ri/qtzMC0xRIz3CoHfGqQVXc=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cryptography
    python-dateutil
    requests
    requests-toolbelt
    urllib3
    ws4py
  ];

  nativeCheckInputs = [
    ddt
    pytestCheckHook
    requests-mock
  ];

  disabledTestPaths = [ "integration" ];

  pythonImportsCheck = [ "pylxd" ];

  meta = {
    description = "Library for interacting with the LXD REST API";
    homepage = "https://pylxd.readthedocs.io/";
    changelog = "https://github.com/canonical/pylxd/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
