{
  lib,
  fetchFromGitHub,
  buildPythonPackage,

  # build-system
  hatchling,

  # dependencies
  django,
  sqlparse,

  # tests
  django-csp,
  html5lib,
  jinja2,
  pygments,
}:

buildPythonPackage rec {
  pname = "django-debug-toolbar";
  version = "9.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "django-commons";
    repo = "django-debug-toolbar";
    tag = version;
    hash = "sha256-aw0fXXPDIL1a4UAG1mtAqCmn3WZoQAKIzv1DYkmEWfw=";
  };

  postPatch = ''
    # not actually used and we don't have django-template-partials packaged
    sed -i "/template_partials/d" tests/settings.py
  '';

  build-system = [ hatchling ];

  dependencies = [
    django
    sqlparse
  ];

  env = {
    DB_BACKEND = "sqlite3";
    DB_NAME = ":memory:";
    DJANGO_SETTINGS_MODULE = "tests.settings";
  };

  nativeCheckInputs = [
    django-csp
    html5lib
    jinja2
    pygments
  ];

  checkPhase = ''
    runHook preCheck
    python -m django test tests
    runHook postCheck
  '';

  pythonImportsCheck = [ "debug_toolbar" ];

  meta = {
    description = "Configurable set of panels that display debug information about the current request/response";
    homepage = "https://github.com/django-commons/django-debug-toolbar";
    changelog = "https://django-debug-toolbar.readthedocs.io/en/latest/changes.html";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
