{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  types-psycopg2,
}:

buildPythonPackage (finalAttrs: {
  pname = "django-types";
  version = "0.25.0";
  pyproject = true;

  src = fetchPypi {
    pname = "django_types";
    inherit (finalAttrs) version;
    hash = "sha256-kD3hkhTzTiz6IG72Xj4zuTC7ltXNErf+0eyXYJOXSdE=";
  };

  build-system = [ hatchling ];

  dependencies = [ types-psycopg2 ];

  meta = {
    description = "Type stubs for Django";
    homepage = "https://github.com/sbdchd/django-types";
    changelog = "https://github.com/sbdchd/django-types/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
