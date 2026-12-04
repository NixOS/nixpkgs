{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,

  # build-system
  hatchling,

  # dependencies
  loguru,
  matplotlib,
  msgpack,
  msgpack-numpy,
  numpy,
  pyvista,
  scipy,
}:

buildPythonPackage (finalAttrs: {
  pname = "emsutil";
  version = "1.1.6-unstable-2026-11-18";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "FennisRobert";
    repo = "emsutil";
    rev = "6a0fe52c9d1ae2b0a41b2d2a6289530eaf60f9ad";
    hash = "sha256-PhRCiedsmjFPKjhfNlnOT7+o3eJEFzpxf+NqBe9eveI=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    loguru
    matplotlib
    msgpack
    msgpack-numpy
    numpy
    pyvista
    scipy
  ];

  pythonRelaxDeps = [
    "numpy"
  ];

  pythonImportsCheck = [
    "emsutil"
  ];

  # TODO: remove after new release (>0.8.3)
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Utilities for the EMerge software suite";
    homepage = "https://github.com/FennisRobert/emsutil";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
