{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  catkin-pkg,
  colcon,
  colcon-cmake,
  colcon-pkg-config,
  colcon-python-setup-py,
  colcon-recursive-crawl,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
  scspell,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-ros";
  version = "0.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-ros";
    tag = finalAttrs.version;
    hash = "sha256-BsGCgFGxOIAGTP4A8bulakMoeUj+Ki6sPIpTQ4L7LSo=";
  };

  build-system = [ setuptools ];

  dependencies = [
    catkin-pkg
    colcon
    colcon-cmake
    colcon-pkg-config
    colcon-python-setup-py
    colcon-recursive-crawl
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
    scspell
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = [
    "test/test_flake8.py"
  ];

  pythonImportsCheck = [ "colcon_ros" ];

  meta = {
    description = "Extension for colcon to support ROS packages";
    homepage = "https://colcon.readthedocs.io";
    downloadPage = "https://github.com/colcon/colcon-ros";
    changelog = "https://github.com/colcon/colcon-ros/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
