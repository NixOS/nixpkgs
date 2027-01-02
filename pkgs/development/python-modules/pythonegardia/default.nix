{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  requests,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pythonegardia";
  version = "1.0.52";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jeroenterheerdt";
    repo = "python-egardia";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lQ/7tH74MllwFe2kF5OcYSb4rQd+yJU1W6ztG4Z6Y0U=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "version='1.0.51'," "version='${finalAttrs.version}',"
  '';

  build-system = [ setuptools ];

  dependencies = [ requests ];

  # Project has no tests, only two test file for manual interaction
  doCheck = false;

  pythonImportsCheck = [ "pythonegardia" ];

  meta = {
    description = "Python interface with Egardia/Woonveilig alarms";
    homepage = "https://github.com/jeroenterheerdt/python-egardia";
    changelog = "https://github.com/jeroenterheerdt/python-egardia/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
