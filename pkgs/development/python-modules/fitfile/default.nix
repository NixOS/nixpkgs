{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fitfile";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tcgoetz";
    repo = "fit";
    tag = "v.${finalAttrs.version}";
    hash = "sha256-yfWDdqauJV9+JRkSFtOrbLhptcK3+3WdTsE/m3GGYWg=";
  };

  build-system = [
    setuptools
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "fitfile" ];

  meta = {
    description = "Python Fit file parser";
    license = lib.licenses.gpl2Only;
    homepage = "https://github.com/tcgoetz/fit";
    maintainers = with lib.maintainers; [ ethancedwards8 ];
  };
})
