{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools_80,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  version = "5.3.post0";
  pname = "roman";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zopefoundation";
    repo = "roman";
    tag = finalAttrs.version;
    hash = "sha256-WAT0TLCP0RzBAk5eQq8GwpoGFTyJMMjjwWvUDTVNecM=";
  };

  build-system = [ setuptools_80 ];

  pythonImportsCheck = [ "roman" ];

  nativeCheckInputs = [ pytestCheckHook ];

  enabledTestPaths = [ "src/tests.py" ];

  meta = {
    description = "Integer to Roman numerals converter";
    changelog = "https://github.com/zopefoundation/roman/blob/${finalAttrs.version}/CHANGES.rst";
    homepage = "https://pypi.org/project/roman/";
    license = lib.licenses.zpl21;
    maintainers = with lib.maintainers; [ sigmanificient ];
    mainProgram = "roman";
  };
})
