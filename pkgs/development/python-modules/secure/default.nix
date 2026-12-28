{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  maya,
  requests,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage rec {
  pname = "secure";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "typeerror";
    repo = "secure";
    tag = "v${version}";
    hash = "sha256-s5XU0r8xmv6IkltusCjJuEB3YTgy1RpdEPQHtA+gAR4=";
  };

  build-system = [ setuptools ];

  dependencies = [
    maya
    requests
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "secure" ];

  meta = {
    description = "Adds optional security headers and cookie attributes for Python web frameworks";
    homepage = "https://github.com/TypeError/secure";
    changelog = "https://github.com/TypeError/secure/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
