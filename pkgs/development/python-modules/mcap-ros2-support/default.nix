{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  mcap,
  pytestCheckHook,
  setuptools,
  setuptools-scm,
}:

buildPythonPackage (finalAttrs: {
  pname = "mcap-ros2-support";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "foxglove";
    repo = "mcap";
    tag = "releases/python/mcap-ros2-support/v${finalAttrs.version}";
    hash = "sha256-DzXce7PP/4qL/wY7Mn6JOsb28TAOcoLulSLnO8c+djw=";
    fetchLFS = true;
  };

  sourceRoot = "source/python/mcap-ros2-support";

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [ mcap ];

  nativeCheckInputs = [ pytestCheckHook ];

  doCheck = true;
  pythonImportsCheck = [ "mcap_ros2" ];

  meta = {
    changelog = "https://github.com/foxglove/mcap/releases/tag/${finalAttrs.src.tag}";
    description = "mcap-ros2-support Python library";
    homepage = "https://mcap.dev/";
    downloadPage = "https://github.com/foxglove/mcap/tree/main/python/mcap-ros2-support";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
