{
  lib,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sharepoint-to-text";
  version = "3.0.0";
  pyproject = true;
  src = python3Packages.fetchPypi {
    pname = "sharepoint_to_text";
    inherit (finalAttrs) version;
    hash = "sha256-fb/odqNfIg3kOGg8osKJ2V5c8RiqMPZLNce1FQfwKDw=";
  };
  build-system = [ python3Packages.hatchling ];
  dependencies = with python3Packages; [
    charset-normalizer
    defusedxml
    mail-parser
    msg-parser
    olefile
    openpyxl
    pycryptodome
    pypdf
    pyxlsb
    xlrd
  ];
  pythonImportsCheck = [ "sharepoint2text.cli" ];
  nativeInstallCheckInputs = [ versionCheckHook ];
  meta = {
    description = "Extract text from Office documents, email and other SharePoint files";
    homepage = "https://github.com/Horsmann/sharepoint-to-text";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.pirate ];
    mainProgram = "sharepoint2text";
  };
})
