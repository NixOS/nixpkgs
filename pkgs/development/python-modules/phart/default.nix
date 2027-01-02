{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  networkx,
  numpy,
  pydot,
  pytest-cov-stub,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "phart";
  version = "2.3.2";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-iBl2Gdobo+Xz68b41XvQzfOD/1Js7WDODAxe5gQAd4Q=";
  };

  build-system = [ hatchling ];

  dependencies = [ networkx ];

  nativeCheckInputs = [
    numpy
    pydot
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "phart" ];

  preCheck = ''
    export PATH=$out/bin:$PATH
  '';

  meta = {
    description = "Python Hierarchical ASCII Representation Tool";
    homepage = "https://github.com/scottvr/phart";
    changelog = "https://github.com/scottvr/phart/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ b-rodrigues ];
  };
})
