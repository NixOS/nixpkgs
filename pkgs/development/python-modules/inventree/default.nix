{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  requests,
  urllib3,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "inventree";
  version = "0.23.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "inventree";
    repo = "inventree-python";
    tag = finalAttrs.version;
    hash = "sha256-YGzy58AbDdZGqkRNw/mRpcmbzsP5rBk2H9diz9RDhfM=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    requests
    urllib3
  ];

  nativeCheckInputs = [ pytestCheckHook ];
<<<<<<< HEAD
<<<<<<< HEAD
  pytestImportsCheck = [ "inventree" ];
=======
<<<<<<< HEAD
  pytestImportsCheck = [ "inventree" ];
=======
  pythonImportsCheck = [ "inventree" ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pythonImportsCheck = [ "inventree" ];
=======
  pytestImportsCheck = [ "inventree" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  disabledTests = [
    # Disable tests requiring dev server
    "file_download"
    "timeout"
    "details"
    "token"
    "create_stuff"
    "add_result"
    "add_template"
    "get_widget"
  ];

  disabledTestPaths = [
    # Disable tests requiring dev server
    "test/test_base.py"
    "test/test_build.py"
    "test/test_company.py"
    "test/test_currency.py"
    "test/test_internal_price.py"
    "test/test_label.py"
    "test/test_order.py"
    "test/test_part.py"
    "test/test_plugin.py"
    "test/test_project_codes.py"
    "test/test_report.py"
    "test/test_stock.py"
  ];

  meta = {
    description = "Python library for communication with inventree via API";
    homepage = "https://github.com/inventree/inventree-python/";
    changelog = "https://github.com/inventree/inventree-python/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      gigahawk
    ];
  };
})
