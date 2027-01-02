{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytube";
  version = "17.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytube";
    repo = "pytube";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r6C9TpRvG1RiuLYAZtN8rJdC/TtrAd3mDkmcEATqSlo=";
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
