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
  version = "12.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jrobichaud";
    repo = "django-structlog";
    tag = finalAttrs.version;
    hash = "sha256-4q3E1GTqh2e0j2x8QXxazjVRuYkQSY7Ud0H4h2UrI6E=";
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
