{
  lib,
  aiohttp,
  buildPythonPackage,
  chalice,
  django,
  fastapi,
  fetchFromGitHub,
  flask,
  hatchling,
  httpx,
  litestar,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-django,
  pytest9_1CheckHook,
  python-multipart,
  quart,
  sanic-testing,
  sanic,
  starlette,
  typing-extensions,
  werkzeug,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "cross-web";
  version = "0.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "usecross";
    repo = "cross-web";
    rev = finalAttrs.version;
    hash = "sha256-JxwzTU17jCQMFNCtmcZVAZQnwDZjHNxCGNdKhkCMoPs=";
  };

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ hatchling ];

  dependencies = [ typing-extensions ];

  optional-dependencies = {
    integrations = [
      fastapi
      httpx
      python-multipart
      starlette
      django
      flask
      werkzeug
      sanic
      aiohttp
      yarl
      quart
      chalice
      litestar
      sanic-testing
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-django
    # pytest.PytestDeprecationWarning: The configuration option "asyncio_default_fixture_loop_scope" is unset.
    pytest9_1CheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pytestFlags = [
    # httpx with starlette.testclient is deprecated
    "-Wignore::starlette.exceptions.StarletteDeprecationWarning"
    # Litestar deprecated this path parameter style
    "-Wignore::litestar.exceptions.base_exceptions.LitestarDeprecationWarning"
  ];

  pythonImportsCheck = [ "cross_web" ];

  preCheck = ''
    export PYTHONPATH="$PYTHONPATH:$PWD/tests"
  '';

  env.DJANGO_SETTINGS_MODULE = "testing._django_settings";

  meta = {
    description = "Universal web framework adapter for Python";
    homepage = "https://github.com/usecross/cross-web";
    changelog = "https://github.com/usecross/cross-web/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
