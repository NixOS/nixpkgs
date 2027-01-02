{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "ct3";
  version = "3.5.0a2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "CheetahTemplate3";
    repo = "cheetah3";
    tag = finalAttrs.version;
    hash = "sha256-3738GYIf9cEBfuXyQvvWdP5vLUm6JqmRtGo1Tekjno0=";
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "Cheetah" ];

  meta = {
    description = "Template engine and code generation tool";
    homepage = "https://www.cheetahtemplate.org/";
    changelog = "https://github.com/CheetahTemplate3/cheetah3/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ pjjw ];
  };
})
