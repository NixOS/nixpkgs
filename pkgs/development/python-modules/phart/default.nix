{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  networkx,
  numpy,
  pytestCheckHook,
  pytest-cov-stub,
  pydot,
  pythonAtLeast,
}:

buildPythonPackage (finalAttrs: {
  pname = "phart";
  version = "2.3.2";

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-iBl2Gdobo+Xz68b41XvQzfOD/1Js7WDODAxe5gQAd4Q=";
  };

  pyproject = true;

  build-system = [
    hatchling
  ];

  preCheck = ''
    export PATH=$out/bin:$PATH
  '';

  dependencies = [
    networkx
  ];

  nativeCheckInputs = [
    numpy
    pytestCheckHook
    pytest-cov-stub
    pydot
  ];

  pythonImportsCheck = [
    "phart"
  ];

  meta = {
    description = "Python Hierarchical ASCII Representation Tool";
    homepage = "https://github.com/scottvr/phart";
    changelog = "https://github.com/scottvr/phart/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ b-rodrigues ];
    broken = !pythonAtLeast "3.14";
  };
})
