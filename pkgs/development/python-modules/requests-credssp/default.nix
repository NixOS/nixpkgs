{
  lib,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  pyspnego,
  pytestCheckHook,
  requests,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "requests-credssp";
  version = "2.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jborean93";
    repo = "requests-credssp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d+CUX1f6FZmx9mrPDdR84R2EsoCdiklAVoMBHZdr40A=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cryptography
    pyspnego
    requests
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  optional-dependencies = {
    kerberos = pyspnego.optional-dependencies.kerberos;
  };

  pythonImportsCheck = [ "requests_credssp" ];

  meta = {
    description = "HTTPS CredSSP authentication with the requests library";
    homepage = "https://github.com/jborean93/requests-credssp";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
