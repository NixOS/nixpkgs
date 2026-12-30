{
  lib,
  buildPythonPackage,
  dep-scan,

  # build
  setuptools,

  # deps
  appthreat-vulnerability-db,
  custom-json-diff,
  cvss,
  ds-xbom-lib,
  jsonschema,
  packageurl-python,
  pyyaml,
  referencing,
  rich,
  toml,

  # test
  writableTmpDirAsHomeHook,
  pytestCheckHook,
  pytest-cov-stub,
}:

buildPythonPackage (finalAttrs: {
  pname = "ds-analysis-lib";
  inherit (dep-scan) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/packages/analysis-lib";

  postPatch = ''
    # Upstream omits nested atom and plugins schema subdirectories from package-data.
    substituteInPlace pyproject.toml \
      --replace-fail '"analysis_lib.evidence" = ["schemas/*.json"]' '"analysis_lib.evidence" = ["schemas/*.json", "schemas/*/*.json"]'
  '';

  build-system = [
    setuptools
  ];

  dependencies = [
    appthreat-vulnerability-db
    custom-json-diff
    cvss
    ds-xbom-lib
    jsonschema
    packageurl-python
    pyyaml
    referencing
    rich
    toml
  ];

  pythonImportsCheck = [ "analysis_lib" ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-cov-stub
  ];

  disabledTests = [
    # Requires unpackaged atom-tools
    "test_golem_package_join_names_the_package_and_the_grain"
    "test_golem_package_on_a_flow_that_reaches_an_endpoint_answers_likely"
    "test_golem_package_without_flows_answers_unknown_not_unreachable"
    "test_golem_weakness_finding_reads_the_join_answer"
    "test_rusi_function_join_states_the_grain"
    "test_rusi_material_in_no_endpoint_closure_answers_unknown_with_callers"
  ];

  meta = {
    description = "Analysis library for owasp depscan";
    inherit (dep-scan.meta)
      homepage
      license
      maintainers
      teams
      ;
  };
})
