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
  version = "2.3.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ntamas";
    repo = "crcmod-plus";
    tag = finalAttrs.version;
    hash = "sha256-1zPQR0MTGlv7ZH3xibl0wFfe5FltNDNJvO3LMbnluBY=";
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
