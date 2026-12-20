{
  lib,
  buildPythonPackage,
  certifi,
  cryptography,
  fetchFromGitHub,
  hatch-fancy-pypi-readme,
  hatch-vcs,
  hatchling,
  pretend,
  pyopenssl,
  pytestCheckHook,
  twisted,
}:

buildPythonPackage (finalAttrs: {
  pname = "pem";
  version = "26.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "hynek";
    repo = "pem";
    tag = finalAttrs.version;
    hash = "sha256-SdTfiRVmW2eVwiBdK5/fngws5AyWR2sTuRx7Xxy8Ba0=";
  };

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
    hatch-vcs
  ];

  nativeCheckInputs = [
    certifi
    cryptography
    pretend
    pyopenssl
    pytestCheckHook
    twisted
  ]
  ++ twisted.optional-dependencies.tls;

  pythonImportsCheck = [ "pem" ];

  meta = {
    description = "Easy PEM file parsing in Python";
    homepage = "https://pem.readthedocs.io/";
    changelog = "https://github.com/hynek/pem/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nyanotech ];
  };
})
