{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  lz4,
  pytestCheckHook,
  setuptools,
  setuptools-scm,
  zstandard,
}:

buildPythonPackage (finalAttrs: {
  pname = "mcap";
  version = "1.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "foxglove";
    repo = "mcap";
    rev = "releases/python/mcap/v${finalAttrs.version}";
    hash = "sha256-DzXce7PP/4qL/wY7Mn6JOsb28TAOcoLulSLnO8c+djw=";
    fetchLFS = true;
  };

  sourceRoot = "source/python/mcap";

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    lz4
    zstandard
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  doCheck = true;
  pythonImportsCheck = [ "mcap" ];

  meta = {
    description = "MCAP Python library";
    changelog = "https://github.com/foxglove/mcap/releases/tag/releases/python/mcap/v${finalAttrs.version}";
    downloadPage = "https://github.com/foxglove/mcap/tree/main/python/mcap";
    homepage = "https://mcap.dev/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
