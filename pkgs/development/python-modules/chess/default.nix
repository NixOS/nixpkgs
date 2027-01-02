{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "chess";
  version = "2.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "niklasf";
    repo = "python-chess";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5YY958zPbnkBX8ga93F+8SucPZ5JWXaI+B9/9YhIDMk=";
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "chess" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    description = "Chess library with move generation, move validation, and support for common formats";
    homepage = "https://github.com/niklasf/python-chess";
    changelog = "https://github.com/niklasf/python-chess/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ smancill ];
  };
})
