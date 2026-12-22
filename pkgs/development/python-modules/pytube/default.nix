{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage rec {
  pname = "pytube";
  version = "16.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytube";
    repo = "pytube";
    tag = "v${version}";
    hash = "sha256-IwrPlOBKgiaRD4zG7Ib/Om/TfxjV8PFKX58epvprA/k=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [ "test_streaming" ];

  pythonImportsCheck = [ "pytube" ];

  meta = {
    changelog = "https://github.com/pytube/pytube/releases/tag/${src.tag}";
    description = "Python 3 library for downloading YouTube Videos";
    mainProgram = "pytube";
    homepage = "https://github.com/nficano/pytube";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
