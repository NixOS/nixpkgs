{
  lib,
  asn1crypto,
  buildPythonPackage,
  cython,
  fetchFromGitHub,
  setuptools-scm,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-pkcs11";
  version = "0.10.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pyauth";
    repo = "python-pkcs11";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fv3tkBp7wWLzMIPsRWF/ErUOGzkyVv4wJuUNawl2LwU=";
  };

  build-system = [
    cython
    setuptools-scm
  ];

  dependencies = [
    asn1crypto
  ];

  # Test require additional setup
  doCheck = false;

  pythonImportsCheck = [ "pkcs11" ];

  meta = {
    changelog = "https://github.com/pyauth/python-pkcs11/releases/tag/${finalAttrs.src.tag}";
    description = "PKCS#11/Cryptoki support for Python";
    homepage = "https://github.com/pyauth/python-pkcs11";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
