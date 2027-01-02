{
  lib,
  aiohttp,
  buildPythonPackage,
  faust-cchardet,
  fetchFromGitHub,
  orjson,
  packaging,
  pythonOlder,
  setuptools,
  tomli,
  tomli-w,
  xmltodict,
  zeroconf,
}:

buildPythonPackage (finalAttrs: {
  pname = "axis";
  version = "76";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "Kane610";
    repo = "axis";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LZe6qQm4nDwzXNi5u0EFAMcZ/iTerRBBOrS6XykzoWg=";
  };

  pythonRelaxBuildSystem = [ "setuptools" ];

  pythonRemoveBuildSystem = [ "wheel" ];

  pythonRelaxDeps = [ "packaging" ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    faust-cchardet
    orjson
    packaging
    tomli
    tomli-w
    xmltodict
    zeroconf
  ];

  # Tests requires a server on localhost
  doCheck = false;

  pythonImportsCheck = [ "axis" ];

  meta = {
    description = "Python library for communicating with devices from Axis Communications";
    homepage = "https://github.com/Kane610/axis";
    changelog = "https://github.com/Kane610/axis/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "axis";
  };
})
