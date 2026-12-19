{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  requests,
  setuptools,
  pytestCheckHook,
  responses,
}:
buildPythonPackage rec {
  pname = "gocardless-pro";
  version = "3.29.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gocardless";
    repo = "gocardless-pro-python";
    tag = "v${version}";
    hash = "sha256-293oP2LlLFDkb1C8KC78AyC9nuUWGnx02MQ7COnChas=";
  };

  build-system = [ setuptools ];

  propagatedBuildInputs = [
    requests
  ];

  pythonImportsCheck = [ "gocardless_pro" ];

  nativeCheckInputs = [
    pytestCheckHook
    responses
  ];

  meta = {
    description = "Client library for the GoCardless Pro API";
    homepage = "https://github.com/gocardless/gocardless-pro-python";
    changelog = "https://github.com/gocardless/gocardless-pro-python/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
