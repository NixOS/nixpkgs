{
  lib,
  buildPythonPackage,
  fetchPypi,

  # build-system
  hatchling,

  # dependencies
  certifi,
  packaging,
  pydantic,
  python-dateutil,
  requests,
  snowflake-connector-python,
  pyyaml,
  typing-extensions,
  urllib3,
}:

buildPythonPackage (finalAttrs: {
  pname = "snowflake-core";
  version = "1.15.0";
  pyproject = true;

  # Legacy package, not available on github, and is used by snowflake-core
  src = fetchPypi {
    pname = "snowflake_core";
    inherit (finalAttrs) version;
    hash = "sha256-0YGCOnhyfuexSWRhcS+fDD9kNluVr1SOmBBPIKF9lpg=";
  };

  build-system = [ hatchling ];

  dependencies = [
    certifi
    packaging
    pydantic
    python-dateutil
    pyyaml
    requests
    snowflake-connector-python
    typing-extensions
    urllib3
  ];

  pythonRelaxDeps = [
    "pyopenssl"
  ];

  # Tests require access to Snowflake
  doCheck = false;

  pythonImportsCheck = [
    "snowflake.core"
  ];

  meta = {
    description = "Subpackage providing Python access to Snowflake entity metadata";
    homepage = "https://pypi.org/project/snowflake.core";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      sarahec
      vtimofeenko
    ];
  };
})
