{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatch-vcs,
  hatchling,
  pint,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "hepunits";
  version = "2.5.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-Z3z+Txx9XTzQW1jsXfZP4Ff3R7Iq/HrYjw6JrlOaCdQ=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pint
  ];

  pythonImportsCheck = [ "hepunits" ];

  meta = {
    description = "Units and constants in the HEP system of units";
    homepage = "https://github.com/scikit-hep/hepunits";
    changelog = "https://github.com/scikit-hep/hepunits/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
