{
  lib,
  alembic,
  aiosqlite,
  buildPythonPackage,
  alembic,
  aiosqlite,
  black,
  jinja2,
  dirty-equals,
  fastapi,
  fetchFromGitHub,
  pdm-backend,
  pydantic,
  pytestCheckHook,
  sqlalchemy,
  typer,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "sqlmodel";
  version = "0.0.48";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fastapi";
    repo = "sqlmodel";
    tag = finalAttrs.version;
    hash = "sha256-qvbU9gatlVNgkRTc3WESn+neD79nE+I8gw3+uKOJYo4=";
  };

  build-system = [ pdm-backend ];

  dependencies = [
    pydantic
    sqlalchemy
    typing-extensions
  ];

  nativeCheckInputs = [
    alembic
    aiosqlite
    black
    jinja2
    dirty-equals
    fastapi
    pytestCheckHook
    typer
  ];

  pythonImportsCheck = [ "sqlmodel" ];

  disabledTestPaths = [
    # Coverage
    "docs_src/tutorial/"
    "tests/test_tutorial/"
  ];

  meta = {
    description = "Module to work with SQL databases";
    homepage = "https://github.com/fastapi/sqlmodel";
    changelog = "https://github.com/fastapi/sqlmodel/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
