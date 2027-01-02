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
  version = "0.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "foxglove";
    repo = "mcap";
    tag = "releases/python/mcap-ros2-support/v${finalAttrs.version}";
    hash = "sha256-l7xJTZiy+cw0eBWyobQTwUvEaxr0RdoFhJ97ae+VUpo=";
    fetchLFS = true;
    sparseCheckout = [
      "python/mcap-ros2-support"
    ];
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
