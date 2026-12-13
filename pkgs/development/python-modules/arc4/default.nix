{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "arc4";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "manicmaniac";
    repo = "arc4";
    tag = finalAttrs.version;
    hash = "sha256-ynbJFkH/oRQqd0LMLC2b7MpkG8oSoE6gXoK8V+iM1r8=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "arc4" ];

  meta = {
    description = "ARCFOUR (RC4) cipher implementation";
    homepage = "https://github.com/manicmaniac/arc4";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ fab ];
  };
})
