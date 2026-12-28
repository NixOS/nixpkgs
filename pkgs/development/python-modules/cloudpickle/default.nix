{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  flit-core_3,

  # tests
  psutil,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "cloudpickle";
  version = "3.1.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cloudpipe";
    repo = "cloudpickle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3GEmsJ/tFaVCcXsldYrItZJ2gE7Z2tPYrzdk+zVzlnU=";
  };

  build-system = [ flit-core_3 ];

  nativeCheckInputs = [
    psutil
    pytestCheckHook
  ];

  pythonImportsCheck = [ "cloudpickle" ];

  disabledTestPaths = [
    # ModuleNotFoundError: No module named 'psutil'
    # (because _make_cwd_env() overwrites $PYTHONPATH)
    "tests/cloudpickle_test.py"
  ];

  meta = {
    changelog = "https://github.com/cloudpipe/cloudpickle/blob/${finalAttrs.src.rev}/CHANGES.md";
    description = "Extended pickling support for Python objects";
    homepage = "https://github.com/cloudpipe/cloudpickle";
    license = lib.licenses.bsd3;
    maintainers = [
      lib.maintainers.Filippo-Galli
    ];
  };
})
