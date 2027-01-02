{
  lib,
  buildPythonPackage,
  callPackage,
  fetchFromGitHub,
  pytestCheckHook,
  python,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pycryptodome";
  version = "4.8.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Legrandin";
    repo = "pycryptodome";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fEWlj9JTBjDeb6jY/n1nL8v7wewBRqmVMXV0EDznAu4=";
  };

  build-system = [ setuptools ];

  postInstall = ''
    # also provide the namespace distributed by pycryptodomex
    ln -s Crypto "$out/${python.sitePackages}/Cryptodome"
  '';

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    export PYTHONPATH="test_vectors:$PYTHONPATH"
  '';

  pythonImportsCheck = [
    "Crypto"
    "Cryptodome"
  ];

  meta = {
    description = "Self-contained cryptographic library";
    homepage = "https://github.com/Legrandin/pycryptodome";
    changelog = "https://github.com/Legrandin/pycryptodome/blob/${finalAttrs.src.tag}/Changelog.rst";
    license = with lib.licenses; [
      bsd2 # and
      asl20
    ];
    maintainers = with lib.maintainers; [ fab ];
  };
})
