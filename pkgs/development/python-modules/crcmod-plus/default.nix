{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "crcmod-plus";
  version = "2.3.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ntamas";
    repo = "crcmod-plus";
    tag = finalAttrs.version;
    hash = "sha256-FqdS3PWFZ0aQ9Ks7l+XIwJ9dzoztiKo3HXKqcbe9bVA=";
  };

  build-system = [
    setuptools
  ];

  pythonImportsCheck = [ "crcmod" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Modernized CRC generator, drop-in replacement for crcmod";
    homepage = "https://github.com/ntamas/crcmod-plus";
    changelog = "https://github.com/ntamas/crcmod-plus/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
