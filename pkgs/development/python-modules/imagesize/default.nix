{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "imagesize";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "shibukawa";
    repo = "imagesize_py";
    tag = finalAttrs.version;
    hash = "sha256-qjJXqy9DMmlSsp+pwfpu2QnsJJlwSPWGeNCiv1bJz5g=";
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "imagesize" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Getting image size from png/jpeg/jpeg2000/gif file";
    homepage = "https://github.com/shibukawa/imagesize_py";
    changelog = "https://github.com/shibukawa/imagesize_py/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
