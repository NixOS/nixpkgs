{
  lib,
  astunparse,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  isPy3k,
}:

buildPythonPackage rec {
  pname = "frilouz";
  version = "0.0.2";
  pyproject = true;

  disabled = !isPy3k;

  src = fetchFromGitHub {
    owner = "QuantStack";
    repo = "frilouz";
    rev = version;
    hash = "sha256-PDZWgnbo9qtCn1IvAKH/HrgdgFehBGJ4TBmE9Un8WHA=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ astunparse ];

  preCheck = "cd test";

  checkPhase = ''
    runHook preCheck
    python -m unittest
    runHook postCheck
  '';

  pythonImportsCheck = [ "frilouz" ];

  meta = {
    homepage = "https://github.com/QuantStack/frilouz";
    description = "Python AST parser adapter with partial error recovery";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ cpcloud ];
  };
}
