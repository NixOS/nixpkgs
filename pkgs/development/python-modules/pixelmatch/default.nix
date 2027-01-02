{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pillow,
  poetry-core,
  pytestCheckHook,
  pytest-benchmark,
}:

buildPythonPackage (finalAttrs: {
  pname = "pixelmatch";
  version = "0.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "whtsky";
    repo = "pixelmatch-py";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tl1y8SASS8XR3ix4DLvwi5OoIs73oxYOF9Z90jPIU4o=";
    fetchLFS = true;
  };

  build-system = [
    poetry-core
  ];

  nativeCheckInputs = [
    pillow
    pytest-benchmark
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pixelmatch" ];

  meta = {
    description = "Pixel-level image comparison library";
    homepage = "https://github.com/whtsky/pixelmatch-py";
    changelog = "https://github.com/whtsky/pixelmatch-py/tree/${finalAttrs.src.tag}#changelog";
    license = lib.licenses.isc;
    teams = [ lib.teams.geospatial ];
  };
})
