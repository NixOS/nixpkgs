{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  #build-system
  setuptools,

  #dependencies
  mcap,

  #tests-inputs
  pytestCheckHook,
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

  sourceRoot = "${finalAttrs.src.name}/python/mcap-ros2-support";

  build-system = [ setuptools ];

  dependencies = [ mcap ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "mcap_ros2" ];

  meta = {
    changelog = "https://github.com/foxglove/mcap/releases/tag/${finalAttrs.src.tag}";
    description = "ROS2 support for the Python MCAP log file format reader";
    homepage = "https://mcap.dev/";
    downloadPage = "https://github.com/foxglove/mcap/tree/main/python/mcap-ros2-support";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
