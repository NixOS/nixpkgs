{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  octodns,
  pytestCheckHook,
  requests,
  setuptools,
}:

buildPythonPackage rec {
  pname = "octodns-desec";
  version = "1.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "rootshell-labs";
    repo = "octodns-desec";
    tag = version;
    hash = "sha256-rrwAH/hhednahT4e4iLUg9oqlyK3LE+iWE/XBnDVgsY=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    octodns
    requests
  ];

  env.OCTODNS_RELEASE = 1;

  pythonImportsCheck = [ "octodns_desec" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "deSEC DNS provider for octoDNS";
    homepage = "https://github.com/rootshell-labs/octodns-desec";
    changelog = "https://github.com/rootshell-labs/octodns-desec/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    teams = [ lib.teams.octodns ];
  };
}
