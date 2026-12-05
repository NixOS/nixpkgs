{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pandas,
  snowflake-connector-python,
}:

buildPythonPackage (finalAttrs: {
  pname = "harlequin-snowflake";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tconbeer";
    repo = "harlequin-snowflake";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K4O29idbsFZuditnqO9S9br36qxGBdFIGnMlMi4tLmA=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    pandas
    snowflake-connector-python
  ]
  ++ snowflake-connector-python.optional-dependencies.pandas;

  pythonRelaxDeps = [
    "pandas"
    "snowflake-connector-python"
  ];

  # To prevent circular dependency
  # as harlequin-snowflake requires harlequin which requires harlequin-snowflake
  doCheck = false;
  pythonRemoveDeps = [
    "harlequin"
  ];

  meta = {
    description = "Harlequin adapter for Snowflake";
    homepage = "https://github.com/tconbeer/harlequin-snowflake";
    changelog = "https://github.com/tconbeer/harlequin-snowflake/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ simon-andrews ];
  };
})
