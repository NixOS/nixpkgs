{
  buildPythonPackage,
  django,
  fetchFromGitHub,
  lib,
  pytest-django,
  pytestCheckHook,
  setuptools-scm,
  icalendar,
  django-recurrence,
}:
buildPythonPackage (finalAttrs: {
  pname = "django-ical";
  version = "1.10.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "django-commons";
    repo = "django-ical";
    tag = finalAttrs.version;
    hash = "sha256-gV5jFuUB/Yd6q8Q3F8zfZQ01JdJ29CxF+Rn3fK+KkAg=";
  };

  build-system = [ setuptools-scm ];

  dependencies = [
    django
    django-recurrence
    icalendar
  ];

  preCheck = ''
    export DJANGO_SETTINGS_MODULE=test_settings
  '';

  disabledTestPaths = [
    # AssertionError: 'Japan' != 'JST': there seems to be wrong raw data feed
    "django_ical/tests/test_feed.py::ICal20FeedTest::test_timezone"
  ];

  pythonImportsCheck = [
    "django_ical"
  ];

  nativeCheckInputs = [
    pytest-django
    pytestCheckHook
  ];

  meta = {
    description = "iCal feeds for Django based on Django's syndication feed framework";
    homepage = "https://github.com/django-commons/django-ical";
    changelog = "https://github.com/django-commons/django-ical/blob/${finalAttrs.src.tag}/CHANGES.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kurogeek ];
  };
})
