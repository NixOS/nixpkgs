{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  django,
  django-debug-toolbar,
  psycopg2,
  jinja2,
  beautifulsoup4,
  pytest-django,
  pytestCheckHook,
  python,
  pytz,
  redis,
  redisTestHook,
  setuptools,
  stdenv,
}:

buildPythonPackage rec {
  pname = "django-cachalot";
  version = "2.9.1";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "noripyt";
    repo = "django-cachalot";
    tag = "v${version}";
    hash = "sha256-s3TKk8YxWQviXpG/gH6o10hFDJFhJzKSL218REPcg5A=";
  };

  patches = [
    # Disable tests for unsupported caching and database types which would
    # require additional running backends
    ./disable-unsupported-tests.patch
  ];

  build-system = [ setuptools ];

  dependencies = [ django ];

  nativeCheckInputs = [
    beautifulsoup4
    django-debug-toolbar
    psycopg2
    jinja2
    pytest-django
    pytestCheckHook
    pytz
    redis
    redisTestHook
  ];

  pythonImportsCheck = [ "cachalot" ];

  # redisTestHook does not work on darwin
  doCheck = !stdenv.hostPlatform.isDarwin;

  preCheck = ''
    export DJANGO_SETTINGS_MODULE=settings
  '';

  pytestFlags = [
<<<<<<< HEAD
<<<<<<< HEAD
    "-o python_files=*.py"
    "-o collect_imported_tests=false"
=======
<<<<<<< HEAD
    "-o python_files=*.py"
    "-o collect_imported_tests=false"
=======
    "-opython_files=*.py"
    "-ocollect_imported_tests=false"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "-opython_files=*.py"
    "-ocollect_imported_tests=false"
=======
    "-o python_files=*.py"
    "-o collect_imported_tests=false"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "cachalot/tests"
    "cachalot/admin_tests"
  ];

  disabledTests = [
    # relies on specific EXPLAIN output format from sqlite, which is not stable
    "test_explain"
    # broken on django-debug-toolbar 6.0
    "test_rendering"
  ];

  meta = {
    description = "No effort, no worry, maximum performance";
    homepage = "https://github.com/noripyt/django-cachalot";
    changelog = "https://github.com/noripyt/django-cachalot/blob/${src.tag}/CHANGELOG.rst";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ onny ];
  };
}
