{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  ecdsa,
  pycryptodome,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "kyber-py";
  version = "1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "GiacomoPope";
    repo = "kyber-py";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K/xPZ3lONR8zjGJKCj/ep2wEefW/H2apeJTcNQFNCH4=";
  };

  build-system = [ hatchling ];

  optional-dependencies = {
    pkcs = [ ecdsa ];
  };

  nativeCheckInputs = [
    pycryptodome
    pytestCheckHook
  ];

  disabledTestPaths = [
    # needs ecdsa, which is marked insecure
    "tests/test_pkcs.py"
  ];

  pythonImportsCheck = [ "kyber_py.ml_kem" ];

  meta = {
    description = "Pure python implementation of ML-KEM (FIPS 203) and CRYSTALS-Kyber";
    homepage = "https://github.com/GiacomoPope/kyber-py";
    changelog = "https://github.com/GiacomoPope/kyber-py/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ kalbasit ];
  };
})
