{
  lib,
  buildPythonPackage,
  dbt-core,
  fetchPypi,
  pytestCheckHook,
  hatchling,
  keyring,
  pycryptodome,
  pyopenssl,
  snowflake-connector-python,
}:

buildPythonPackage (finalAttrs: {
  pname = "dbt-snowflake";
  version = "1.12.5";
  pyproject = true;

  # missing tags on GitHub
  src = fetchPypi {
    pname = "dbt_snowflake";
    inherit (finalAttrs) version;
    hash = "sha256-Ysm6Sujp3YecPBpkJwncIVripkS97fUu3zklCmdh3I0=";
  };

  pythonRelaxDeps = [
    "certifi"
  ];

  build-system = [ hatchling ];

  dependencies = [
    dbt-core
    keyring
    pyopenssl
    snowflake-connector-python
  ];

  nativeCheckInputs = [
    # tests/unit/test_private_keys.py imports Crypto
    pycryptodome
    pytestCheckHook
  ];

  enabledTestPaths = [ "tests/unit" ];

  pytestFlags = [
    # pyproject.toml specifies -n auto which only pytest-xdist understands
    "--override-ini=addopts="
  ];

  pythonImportsCheck = [ "dbt.adapters.snowflake" ];

  meta = {
    description = "Plugin enabling dbt to work with Snowflake";
    homepage = "https://github.com/dbt-labs/dbt-adapters/blob/main/dbt-snowflake";
    changelog = "https://github.com/dbt-labs/dbt-adapters/blob/main/dbt-snowflake/CHANGELOG.md";
    license = lib.licenses.asl20;
  };
})
