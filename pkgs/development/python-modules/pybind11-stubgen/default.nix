{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pybind11-stubgen";
  version = "3.1.0";
  pyproject = true;

  build-system = [ setuptools ];

  src = fetchFromGitHub {
    owner = "pybind";
    repo = "pybind11-stubgen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oJpbIWCYI4s74aqJsoGOPXVP3haJw1SRPUjojv8r+EQ=";
  };

  # For testing purposes, the upstream source uses a shell script to build the pybind11
  # project and compares the generated stub file with a preset one.
  # This process requires network access and takes considerable time to complete.
  # Therefore, I disabled the check phase.
  doCheck = false;

  pythonImportsCheck = [ "pybind11_stubgen" ];

  meta = {
    changelog = "https://github.com/pybind/pybind11-stubgen/releases/tag/v${finalAttrs.version}";
    description = "Generates stubs for python modules";
    homepage = "https://github.com/pybind/pybind11-stubgen";
    license = lib.licenses.bsd3Lbnl;
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
