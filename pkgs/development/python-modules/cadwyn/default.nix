{
  lib,
  buildPythonPackage,
  hatchling,
  pytestCheckHook,
  # runtime dependencies
  cadwyn-core,
  fastapi,
  jinja2,
  pydantic,
  starlette,
  typing-extensions,
  typing-inspection,
  # test dependencies
  dirty-equals,
  fastapi-pagination,
  httpx,
  inline-snapshot,
  packaging,
  pydantic-settings,
  pytest-fixture-classes,
  python-multipart,
  sqlalchemy,
  sqlmodel,
  svcs,
  typer,
  uvicorn,
}:

buildPythonPackage (finalAttrs: {
  pname = "cadwyn";
  pyproject = true;
  inherit (cadwyn-core) version src;

  build-system = [ hatchling ];

  dependencies = [
    cadwyn-core
    fastapi
    jinja2
    pydantic
    starlette
    typing-extensions
    typing-inspection
  ];

  pythonImportsCheck = [ "cadwyn" ];

  nativeCheckInputs = [
    dirty-equals
    fastapi-pagination
    httpx
    inline-snapshot
    packaging
    pydantic-settings
    pytest-fixture-classes
    pytestCheckHook
    python-multipart
    sqlalchemy
    sqlmodel
    svcs
    typer
    uvicorn
  ];

  disabledTests = [
    # Tries to find cadwyn executable in sys.executable.parent which does not exist during checkPhase
    "test__cadwyn_console_script__run_from_directory_with_user_modules__should_import_them_from_that_directory"
    "test__render_module__from_app_directory__should_print_module_schemas_in_that_version"
    "test__render_model__from_app_directory__should_print_schema_in_that_version"

    # These tests spawn a subprocess and hide installed packages by checking
    # sysconfig.get_path("purelib"), which does not work when each dependency
    # lives in its own Nix store path.
    "test__import__without_fastapi_and_its_dependencies__should_succeed"
    "test__generate_versioned_models__without_fastapi_and_its_dependencies__should_generate_the_models"
    "test__migrate_request__without_fastapi_and_its_dependencies__should_migrate_the_request_without_headers"
    "test__migrate_response__without_fastapi_and_its_dependencies__should_migrate_the_response_without_headers"
    "test__migrate_request_and_response__with_headers_without_starlette__should_raise_cadwyn_error"
    "test__migrations__that_use_headers_without_starlette__should_raise_cadwyn_error"
    "test__migrations__that_copy_the_request_without_starlette__should_work"

    # Deferred generic models keep a mock serializer with pydantic 2.13.4
    "test__generate_versioned_models__bare_generic_whose_nested_models_share_a_qualname__should_validate_old_model"
  ];

  meta = {
    description = "Production-ready community-driven modern Stripe-like API versioning in FastAPI";
    homepage = "https://github.com/zmievsa/cadwyn";
    changelog = "https://github.com/zmievsa/cadwyn/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ taranarmo ];
  };
})
