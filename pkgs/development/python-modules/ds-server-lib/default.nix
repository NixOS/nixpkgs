{
  lib,
  buildPythonPackage,
  dep-scan,

  # build
  setuptools,

  # deps
  appthreat-vulnerability-db,
  custom-json-diff,
  ds-analysis-lib,
  quart,
  rich,

  # test
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "ds-server-lib";
  inherit (dep-scan) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/packages/server-lib";

  build-system = [
    setuptools
  ];

  dependencies = [
    appthreat-vulnerability-db
    custom-json-diff
    ds-analysis-lib
    quart
    rich
  ];

  pythonImportsCheck = [ "server_lib" ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-cov-stub
    pytest-asyncio
  ];

  disabledTests = [
    # AssertionError
    "test_validate_remote_url_accepts_plain_public_url"
    # Requires dep-scan (circular dependency)
    "test_go_scan_request_reaches_golem_without_a_cgo_opt_in"
    "test_go_scan_request_runs_golem_with_cgo_disabled"
  ];

  meta = {
    description = "Server library for owasp depscan";
    inherit (dep-scan.meta)
      homepage
      license
      maintainers
      teams
      ;
  };
})
