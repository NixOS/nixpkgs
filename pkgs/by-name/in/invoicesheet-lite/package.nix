{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "invoicesheet-lite";
  version = "0.1.0";
  pyproject = true;

  src = fetchPypi {
    pname = "invoicesheet_lite";
    inherit (finalAttrs) version;
    hash = "sha256-/4N8n+pn0aENAPgcqLzG/OB0qIIuSj8o1LsKsd3ynhU=";
  };

  build-system = [ python3Packages.setuptools ];

  dependencies = with python3Packages; [
    openpyxl
    pypdf
  ];

  pythonImportsCheck = [ "invoicesheet_lite" ];

  meta = {
    description = "Convert up to 10 invoice PDFs to an Excel workbook locally (free lite CLI)";
    homepage = "https://github.com/bailey3039/invoicesheet";
    license = lib.licenses.mit;
    mainProgram = "invoicesheet-lite";
    maintainers = with lib.maintainers; [ bailey3039 ];
  };
})
