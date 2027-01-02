{
  lib,
  buildPythonPackage,
  fetchPypi,
  numpy,
  scipy,
  setuptools,
  protobuf,
  onnx,
  scikit-learn,
  onnxconverter-common,
  onnxruntime,
  pandas,
  unittestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "skl2onnx";
  version = "1.21.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-0YTroLtXOsX1lRCxB7BmcuxcRJ87Hm8akd9H17xVD8A=";
  };

  build-system = [ setuptools ];

  propagatedBuildInputs = [
    numpy
    scipy
    protobuf
    onnx
    scikit-learn
    onnxconverter-common
  ];

  pythonRelaxDeps = [ "scikit-learn" ];

  nativeCheckInputs = [
    onnxruntime
    pandas
    unittestCheckHook
  ];

  unittestFlags = [
    "--start-directory=tests"
  ];

  # Core dump
  doCheck = false;

  pythonImportsCheck = [ "skl2onnx" ];

  meta = {
    description = "Convert scikit-learn models to ONNX";
    changelog = "https://github.com/onnx/sklearn-onnx/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
  };
})
