{
  lib,
  buildPythonPackage,
  fetchPypi,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "simp-sexp";
  version = "0.3.3";
  pyproject = true;

  src = fetchPypi {
    pname = "simp_sexp";
    inherit (finalAttrs) version;
    hash = "sha256-LcmQWB2beLC6wCEIXUes+b0wVJ7bFN4/IuA57KjSKsE=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "simp_sexp" ];

  meta = {
    description = "Simple S-expression parser";
    homepage = "https://github.com/devbisme/simp_sexp";
    changelog = "https://github.com/devbisme/simp_sexp/blob/v${finalAttrs.version}/HISTORY.md";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
