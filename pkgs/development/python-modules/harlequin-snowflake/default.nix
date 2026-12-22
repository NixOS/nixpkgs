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

  pythonRemoveDeps = [
    # circular dependency
    "harlequin"
  ];
  pythonRelaxDeps = [
    "pandas"
    "snowflake-connector-python"
  ];
  dependencies = [
    pandas
    snowflake-connector-python
  ]
  ++ snowflake-connector-python.optional-dependencies.pandas;

  # Circular dependency with harlequin
  doCheck = false;

  meta = {
    description = "Harlequin adapter for Snowflake";
    homepage = "https://github.com/tconbeer/harlequin-snowflake";
    changelog = "https://github.com/tconbeer/harlequin-snowflake/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ simon-andrews ];
  };
})
