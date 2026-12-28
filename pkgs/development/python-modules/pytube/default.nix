{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytube";
  version = "17.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytube";
    repo = "pytube";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HX5Oxdg5A4QVGuaPC1NuFHX76qeq+68AkTVNIKuWPS0=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [ "test_streaming" ];

  pythonImportsCheck = [ "pytube" ];

  meta = {
    changelog = "https://github.com/pytube/pytube/releases/tag/${finalAttrs.src.tag}";
    description = "Python 3 library for downloading YouTube Videos";
    mainProgram = "pytube";
    homepage = "https://github.com/nficano/pytube";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
