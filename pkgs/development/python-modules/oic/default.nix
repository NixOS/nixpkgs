{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  requests,
  pycryptodomex,
  pydantic-settings,
  pyjwkest,
  mako,
  cryptography,
  defusedxml,

  # tests
  pytestCheckHook,
  freezegun,
  responses,
  testfixtures,
}:

buildPythonPackage rec {
  pname = "oic";
  version = "1.8.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "CZ-NIC";
    repo = "pyoidc";
    tag = version;
    hash = "sha256-H+/g3bys1bpdVkKAhCpC1us/IuxHQm9V3BqPRPF3hRU=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    requests
    pycryptodomex
    pydantic-settings
    pyjwkest
    mako
    cryptography
    defusedxml
  ];

  nativeCheckInputs = [
    pytestCheckHook
    freezegun
    responses
    testfixtures
  ];

  pythonImportsCheck = [ "oic" ];

  meta = {
    description = "OpenID Connect implementation in Python";
    homepage = "https://github.com/CZ-NIC/pyoidc";
    changelog = "https://github.com/CZ-NIC/pyoidc/releases/tag/${version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ veprbl ];
  };
}
