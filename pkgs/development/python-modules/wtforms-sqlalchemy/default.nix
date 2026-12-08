{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  sqlalchemy,
  wtforms,
}:

buildPythonPackage {
  pname = "wtforms-sqlalchemy";
  version = "0.4.2-unstable-2026-10-22";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pallets-eco";
    repo = "wtforms-sqlalchemy";
    rev = "de4a20bc725fead457bb9834cfdcb68aa67b31d3";
    hash = "sha256-TJx3r2mHa8pa+40K7he4mONH3iDajBSdY7YAf4DDLoo=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    sqlalchemy
    wtforms
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pytestFlags = [
    "-Wignore::DeprecationWarning"
  ];

  pythonImportsCheck = [ "wtforms_sqlalchemy" ];

  meta = {
    description = "WTForms integration for SQLAlchemy";
    homepage = "https://github.com/pallets-eco/wtforms-sqlalchemy";
    changelog = "https://github.com/pallets-eco/wtforms-sqlalchemy/blob/main/CHANGES.rst";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
}
