{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  numpy,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "wquantiles";
  version = "0.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nudomarinero";
    repo = "wquantiles";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bvDNm7VXDy2kkpiy6WJ+8j1r/JjDNCZ1MX6zRzj/cS8=";
  };

  build-system = [ poetry-core ];

  dependencies = [ numpy ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [
    "weighted"
    "wquantiles"
  ];

  meta = {
    description = "Weighted quantiles, including weighted median, based on numpy";
    homepage = "https://github.com/nudomarinero/wquantiles";
    changelog = "https://github.com/nudomarinero/wquantiles/blob/v${finalAttrs.version}/CHANGES.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bohreromir ];
  };
})
