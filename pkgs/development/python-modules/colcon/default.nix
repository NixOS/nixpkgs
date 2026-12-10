{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  # build-system
  setuptools,
  # dependencies
  distlib,
  empy,
  packaging,
  python-dateutil,
  pyyaml,
  # tests
  flake8,
  pytestCheckHook,
  pytest-cov-stub,
  pytest-repeat,
  pytest-rerunfailures,
  scspell,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "colcon-core";
  version = "0.21.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "colcon";
    repo = "colcon-core";
    tag = finalAttrs.version;
    hash = "sha256-ZjfOgw/fvRe1WhZTX7FdExsN95PNOrKcy46/m3JeerA=";
  };

  # Upstream tracking issue: https://github.com/ros2/ros2/issues/1738
  # This will break some functionality of building setuptools packages using colcon, other package types should work fine
  #patches = [ ./0001-update-setuptools.patch ];

  build-system = [ setuptools ];

  dependencies = [
    empy
    distlib
    packaging
    python-dateutil
    pyyaml
  ];

  nativeCheckInputs = [
    flake8
    pytestCheckHook
    pytest-cov-stub
    pytest-repeat
    pytest-rerunfailures
    scspell
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [ "test/" ];

  enabledTests = [ "test" ];

  pythonImportsCheck = [ "colcon_core" ];

  pythonRemoveDeps = [
    # We use pytest-cov-stub instead (and it is not a runtime dependency anyways)
    "pytest-cov"
    # Upper bound on setuptools is too strict for nixpkgs
    "setuptools"
  ];

  meta = {
    description = "Command line tool to build sets of software packages";
    homepage = "https://colcon.readthedocs.io/en/released/";
    downloadPage = "https://github.com/colcon/colcon-core";
    changelog = "https://github.com/colcon/colcon-core/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      amronos
      guelakais
    ];
    mainProgram = "colcon";
  };
})
