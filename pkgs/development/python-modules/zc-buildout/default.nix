{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  packaging,
  pip,
  platformdirs,
  setuptools,
  wheel,
}:

buildPythonPackage rec {
  pname = "zc-buildout";
  version = "6.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "buildout";
    repo = "buildout";
    tag = version;
    hash = "sha256-933tN/EkN7l4xS4GzKGmt1cBSv0gCDKEoEHAKt8KBHo=";
  };

  build-system = [ setuptools ];

  dependencies = [
    packaging
    pip
    platformdirs
    setuptools
    wheel
  ];

  doCheck = false; # Missing package & BLOCKED on "zc.recipe.egg"

  pythonImportsCheck = [ "zc.buildout" ];

  pythonNamespaces = [ "zc" ];

  meta = {
    description = "Software build and configuration system";
    mainProgram = "buildout";
    downloadPage = "https://github.com/buildout/buildout";
    homepage = "https://www.buildout.org";
    license = lib.licenses.zpl21;
    maintainers = with lib.maintainers; [ gotcha ];
  };
}
