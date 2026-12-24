{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  pytestCheckHook,
  numpy,
  scipy,
  stdenv,
}:

buildPythonPackage rec {
  pname = "threadpoolctl";
  version = "3.8.0";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "joblib";
    repo = "threadpoolctl";
    tag = version;
    hash = "sha256-JXOUNdHM9IwZWnSu7UppYHSXW3sLTDQiLX+qaD15OZQ=";
  };

  nativeBuildInputs = [ flit-core ];

  nativeCheckInputs = [
    pytestCheckHook
    numpy
    scipy
  ];

  disabledTests = [
    # accepts a limited set of cpu models based on project
    # developers' hardware
    "test_architecture"
    # https://github.com/joblib/threadpoolctl/issues/128
    "test_command_line_command_flag"
    "test_command_line_import_flag"
    "test_controller_info_actualized"
    "test_set_threadpool_limits_by_api"
    "test_set_threadpool_limits_no_limit"
    "test_threadpool_limits_by_prefix"
    "test_threadpool_limits_function_with_side_effect"
    "test_threadpool_limits_manual_restore"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # numpy only subprocess doesn't load BLAS as expected
    "test_get_cached_controller"
  ];

  pythonImportsCheck = [ "threadpoolctl" ];

  meta = {
    homepage = "https://github.com/joblib/threadpoolctl";
    description = "Helpers to limit number of threads used in native libraries";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ bcdarwin ];
  };
}
