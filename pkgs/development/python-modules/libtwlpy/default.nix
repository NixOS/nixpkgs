{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pycryptodome,
  requests,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "libtwlpy";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NinjaCheetah";
    repo = "libTWLPy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hXd6p9mUxNB1cUy+WhAqSM/7lNYNqVQUmdlHdjI1Ypc=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    pycryptodome
    requests
  ];

  pythonImportsCheck = [
    "libTWLPy"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A modern Python library for handling files and formats used by the DSi";
    homepage = "https://github.com/NinjaCheetah/libTWLPy";
    changelog = "https://github.com/NinjaCheetah/libTWLPy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ matthewcroughan ];
  };
})
