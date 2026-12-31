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
  atom-tools,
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
    atom-tools
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-cov-stub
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
