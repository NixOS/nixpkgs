{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchPypi,
  pydantic,
  python-dotenv,
  pyyaml,
  requests,
  setuptools,
  tabulate,
  urllib3,
  validators,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyamplipi";
  version = "0.4.12";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-cckipWc0+NxY6TdCHPfzNAkwlSh7w+yziTdu+YM7FP0=";
  };

  postPatch = ''
    substituteInPlace requirements.txt \
      --replace-fail 'argparse>=1.4.0' "" \
      --replace-fail 'setuptools>=60.5.0' ""
  '';

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    pydantic
    python-dotenv
    pyyaml
    requests
    tabulate
    urllib3
    validators
  ];

  doCheck = false; # no tests in the sdist
  pythonImportsCheck = [ "pyamplipi.amplipi" ];

  meta = {
    description = "Python API for the AmpliPi multi-zone audio controller";
    homepage = "https://github.com/brianhealey/pyamplipi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tebriel ];
    mainProgram = "pyamplipi";
  };
})
