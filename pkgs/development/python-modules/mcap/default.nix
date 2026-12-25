{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  lz4,
  pytestCheckHook,
  setuptools,
  zstandard,
}:

buildPythonPackage (finalAttrs: {
  pname = "mcap";
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "foxglove";
    repo = "mcap";
    tag = "releases/python/mcap/v${finalAttrs.version}";
    # the test fixtures live outside python/mcap in the monorepo, under git-lfs
    fetchLFS = true;
    sparseCheckout = [
      "python/mcap"
      "testdata/mcap"
      "tests/conformance/data/OneMessage"
    ];
    hash = "sha256-PAPVrrdbO/tNxzdLXVbAkPQJW7B2HhMy+9bj3RvNONk=";
  };

  sourceRoot = "${finalAttrs.src.name}/python/mcap";

  build-system = [ setuptools ];

  dependencies = [
    lz4
    zstandard
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "mcap" ];

  meta = {
    description = "Python library for reading and writing MCAP log files";
    homepage = "https://mcap.dev/";
    downloadPage = "https://github.com/foxglove/mcap/tree/main/python/mcap";
    changelog = "https://github.com/foxglove/mcap/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      guelakais
      jfr
    ];
  };
})
