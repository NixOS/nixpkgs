{
  lib,
  astunparse,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  unittestCheckHook,
  isPy3k,
}:

buildPythonPackage (finalAttrs: {
  pname = "frilouz";
  version = "0.0.2";
  pyproject = true;

  disabled = !isPy3k;

  src = fetchFromGitHub {
    owner = "QuantStack";
    repo = "frilouz";
    tag = finalAttrs.version;
    hash = "sha256-PDZWgnbo9qtCn1IvAKH/HrgdgFehBGJ4TBmE9Un8WHA=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [
    unittestCheckHook
    astunparse
  ];

  unittestFlags = [ "--start-directory=test" ];

  pythonImportsCheck = [ "frilouz" ];

  meta = {
    homepage = "https://github.com/QuantStack/frilouz";
    description = "Python AST parser adapter with partial error recovery";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ cpcloud ];
  };
})
