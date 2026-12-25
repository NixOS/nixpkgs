{
  lib,
  aiohttp,
  buildPythonPackage,
  click,
  fetchFromGitHub,
  incremental,
  setuptools,
  pyjwt,
  typer,
}:

buildPythonPackage (finalAttrs: {
  pname = "ovoenergy";
  version = "3.0.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "timmo001";
    repo = "ovoenergy";
    tag = finalAttrs.version;
    hash = "sha256-xtqIrhJJ1Zuhva/AQ7B05rtYGqx+ohAXVONolWqwNzY=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail .dev0 ""
  '';

  pythonRelaxDeps = [ "typer" ];

  build-system = [
    incremental
    setuptools
  ];

  nativeBuildInputs = [ incremental ];

  dependencies = [
    aiohttp
    click
    pyjwt
    typer
  ];

  # Project has no tests
  doCheck = false;

  pythonImportsCheck = [ "ovoenergy" ];

  meta = {
    description = "Python client for getting data from OVO's API";
    homepage = "https://github.com/timmo001/ovoenergy";
    changelog = "https://github.com/timmo001/ovoenergy/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
