{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pycryptodomex,
  setuptools,
}:

buildPythonPackage rec {
  pname = "motionblinds";
  version = "0.6.32";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "starkillerOG";
    repo = "motion-blinds";
    tag = version;
    hash = "sha256-07ECygxED5ZKqbeay7qOXdNYiJ8gv7cK9gUTr5CKEeY=";
  };

  build-system = [ setuptools ];

  dependencies = [ pycryptodomex ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "motionblinds" ];

  meta = {
    description = "Python library for interfacing with Motion Blinds";
    homepage = "https://github.com/starkillerOG/motion-blinds";
    changelog = "https://github.com/starkillerOG/motion-blinds/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
