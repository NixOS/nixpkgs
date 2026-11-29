{
  lib,
  fetchPypi,
  python3,
  python3Packages,
  zlib,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "macs3";
  version = "3.1.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs)
      pname
      version
      ;
    hash = "sha256-quVIuGq2UnF9yigfouM2RfwdyAkSZMy/fOCc+KE1MuA=";
  };

  buildInputs = [ zlib ];
  build-system = with python3.pkgs; [
    cython
    numpy
    setuptools
  ];

  dependencies = with python3.pkgs; [
    numpy
    scipy
    pandas
    anndata
    hmmlearn
    scikit-learn
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = with python3.pkgs; [
    # pytest
    # unittestCheckHook
    pytestCheckHook
  ];

  # none work :(
  # pytestFlags = ["test/"];
  # enabledTestPaths = [
  #   "test"
  # ];
  # doCheck = false;
  # unittestFlagsArray = [
  #   "-s"
  #   "test"
  # ];

  pythonImportsCheck = [ "MACS3" ];

  meta = {
    description = "Model-based Analysis for ChIP-Seq";
    mainProgram = "macs3";
    homepage = "https://github.com/macs3-project/MACS/";
    changelog = "https://github.com/macs3-project/MACS/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
