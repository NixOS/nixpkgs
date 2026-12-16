{
  lib,
  fetchFromGitHub,
  immich,
  buildPythonPackage,
  # build-system
  hatchling,
  # dependencies
  numpy,
  onnx,
  onnx-ir,
  onnxscript,
  safetensors,
}:
buildPythonPackage (finalAttrs: {
  pname = "immich-model";
  version = "0-unstable-2026-11-10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "immich-app";
    repo = "ml-models";
    rev = "0de5234e6cc35ebc24edf6251e151df784559cb9";
    hash = "sha256-uTMvd6ST0pC2IRWGv/GB/c6bYlklrCEIGLyRcc4aR60=";
  };

  pythonRelaxDeps = [
    "safetensors"
  ];

  build-system = [
    hatchling
  ];

  dependencies = [
    numpy
    onnx
    onnx-ir
    onnxscript
    safetensors
  ];

  meta = {
    description = "${immich.meta.description} (machine learning models)";
    homepage = "https://github.com/immich-app/ml-models";
    license = lib.licenses.agpl3Only;
    inherit (immich.meta) maintainers platforms;
  };
})
