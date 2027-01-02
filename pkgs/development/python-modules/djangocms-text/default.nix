{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  django-cms,
  lxml,
  nh3,
  packaging,
  pillow,
}:

buildPythonPackage rec {
  pname = "djangocms-text";
  version = "1.1.1";
  pyproject = true;

  src = fetchPypi {
    inherit version;
    pname = "djangocms_text";
    hash = "sha256-OcwFhvtRuTFG8BETdBYgB/uSJpeyq35Ypzo1r6A8+kk=";
  };

  build-system = [ setuptools ];

  dependencies = [
    django-cms
    lxml
    nh3
    packaging
    pillow
  ];

  # Upstream tests require JS/playwright tooling
  doCheck = false;

  pythonImportsCheck = [ "djangocms_text" ];

  meta = {
    description = "Rich Text Plugin for django CMS";
    homepage = "https://github.com/django-cms/djangocms-text";
    changelog = "https://github.com/django-cms/djangocms-text/releases/tag/${version}";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.onny ];
  };
}
