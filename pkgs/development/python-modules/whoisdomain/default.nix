{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  tld,
  whodap,
}:

buildPythonPackage (finalAttrs: {
  pname = "whoisdomain";
  version = "2.20261218.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mboot-github";
    repo = "WhoisDomain";
    tag = finalAttrs.version;
    hash = "sha256-7ZjkmAhqp84RSCeqXI1xby8IybYLQbTqAJQg8fgCx34=";
  };

  build-system = [ hatchling ];

  dependencies = [
    tld
    whodap
  ];

  pythonImportsCheck = [ "whoisdomain" ];

  # Tests require network access
  doCheck = false;

  meta = {
    description = "Module to perform whois lookups";
    homepage = "https://github.com/mboot-github/WhoisDomain";
    changelog = "https://github.com/mboot-github/WhoisDomain/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "whoisdomain";
  };
})
