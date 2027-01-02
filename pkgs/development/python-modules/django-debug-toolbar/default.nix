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
  version = "8.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "django-commons";
    repo = "django-debug-toolbar";
    tag = version;
    hash = "sha256-OwMul+wGKLU9LwybsCtqV51lp/CQvexP0TWJSg8E3iQ=";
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

  # html5lib is marked insecure
  doCheck = false;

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
