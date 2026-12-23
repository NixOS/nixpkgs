{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  django,
  pytest-django,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "django-js-asset";
  version = "6.0a2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "feincms";
    repo = "django-js-asset";
    tag = version;
    hash = "sha256-qaE+ijL053AOS84YFWhohoIEa2muMdWPoNhBHEiUIZ8=";
  };

  build-system = [ hatchling ];

  dependencies = [ django ];

  pythonImportsCheck = [ "js_asset" ];

  nativeCheckInputs = [
    pytest-django
    pytestCheckHook
  ];

  preCheck = ''
    export DJANGO_SETTINGS_MODULE=tests.testapp.settings
  '';

  meta = {
    changelog = "https://github.com/feincms/django-js-asset/blob/${version}/CHANGELOG.rst";
    description = "Script tag with additional attributes for django.forms.Media";
    homepage = "https://github.com/feincms/django-js-asset";
    maintainers = with lib.maintainers; [ hexa ];
    license = lib.licenses.bsd3;
  };
}
