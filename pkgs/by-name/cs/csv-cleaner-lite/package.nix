{
  lib,
  python3Packages,
  fetchPypi,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "csv-cleaner-lite";
  version = "0.1.1";
  pyproject = true;

  src = fetchPypi {
    pname = "csv_cleaner_lite";
    inherit (finalAttrs) version;
    hash = "sha256-kHYdV0nzl15rHBH5EA0zHrXro63/73tLd+Jw9xIyBnI=";
  };

  build-system = [ python3Packages.setuptools ];

  meta = {
    homepage = "https://bailey3039.github.io/csv-cleaner-toolkit/";
    description = "Clean a CSV file: trim whitespace, drop empty rows/columns, remove exact duplicates";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bailey3039 ];
    mainProgram = "csv-cleaner-lite";
  };
})
