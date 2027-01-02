{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pycryptodome,
  requests,
  types-requests,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  name = "libwiipy";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NinjaCheetah";
    repo = "libWiiPy";
    rev = "539ced36a730e05638d4b9f104c6f2a80f1f75b2";
    hash = "sha256-A0vE0/9avZp7j6vc2pQCOTfR+QHtk5K03p1BdLBz8M0=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    pycryptodome
    requests
    types-requests
  ];

  pythonImportsCheck = [
    "libWiiPy"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A modern Python library for handling files and formats used by the Wii";
    homepage = "https://github.com/NinjaCheetah/libWiiPy";
    changelog = "https://github.com/NinjaCheetah/libWiiPy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
  };
})

