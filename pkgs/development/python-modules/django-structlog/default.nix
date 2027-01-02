{
  asgiref,
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  setuptools,
  django,
  django-allauth,
  crispy-bootstrap5,
  django-environ,
  django-extensions,
  django-ipware,
  django-ninja,
  django-redis,
  djangorestframework,
  structlog,
  celery,
  factory-boy,
  pytest-asyncio,
  pytest-django,
  pytest-env,
  pytest-mock,
  redisTestHook,
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "django-structlog";
  version = "11.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jrobichaud";
    repo = "django-structlog";
    tag = finalAttrs.version;
    hash = "sha256-8shICYmgl1u0dHNjK09QMxuwCJiS1zBKbcQtRB73gdw=";
  };

  build-system = [ setuptools ];

  dependencies = [
    asgiref
    django
    structlog
    django-ipware
  ];

  optional-dependencies = {
    celery = [ celery ];
    commands = [ django-extensions ];
  };

  # Same invocation as upstream's tox configuration; the demo project requires Django 6.0
  preCheck = ''
    export DJANGO_SETTINGS_MODULE=config.settings.test
  '';

  enabledTestPaths = [ "test_app" ];

  pythonImportsCheck = [
    "django_structlog"
  ];

  nativeCheckInputs = [
    redisTestHook
    factory-boy
    pytest-asyncio
    pytest-django
    pytest-env
    pytest-mock
    pytestCheckHook
    django-allauth
    crispy-bootstrap5
    django-environ
    django-ninja
    django-redis
    djangorestframework
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Structured Logging for Django";
    homepage = "https://github.com/jrobichaud/django-structlog";
    changelog = "https://github.com/jrobichaud/django-structlog/blob/${finalAttrs.src.tag}/docs/changelog.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kurogeek ];
  };
})
