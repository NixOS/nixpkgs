{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  uv-build,

  # dependencies
  asgiref,
  django,
  minify-html,

  # tests
  pytest-django,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "django-minify-html";
  version = "1.15.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "adamchainz";
    repo = "django-minify-html";
    tag = version;
    hash = "sha256-w2kZSpoO7XpAP+ghZPelNaNxlvLWni72D0TJCDNOJO8=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv-build>=0.12.1,<0.13" uv-build
  '';

  build-system = [
    uv-build
  ];

  dependencies = [
    asgiref
    django
    minify-html
  ];

  nativeCheckInputs = [
    pytest-django
    pytestCheckHook
  ];

  preCheck = ''
    export DJANGO_SETTINGS_MODULE=tests.settings
  '';

  pythonImportsCheck = [
    "django_minify_html"
  ];

  meta = {
    description = "Use minify-html, the extremely fast HTML + JS + CSS minifier, with Django";
    homepage = "https://github.com/adamchainz/django-minify-html";
    changelog = "https://github.com/adamchainz/django-minify-html/blob/${src.rev}/CHANGELOG.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
  };
}
