{
  buildPythonPackage,
  django,
  django-modelcluster,
  fetchFromGitHub,
  lib,
  python,
}:

buildPythonPackage (finalAttrs: {
  pname = "django-permissionedforms";
  version = "0.1";
  format = "setuptools";

  src = fetchFromGitHub {
    repo = "django-permissionedforms";
    owner = "wagtail";
    rev = "v${finalAttrs.version}";
    hash = "sha256-DQzPGmh5UEVpGWnW3IrEVPkZZ8mdiW9J851Ej4agTDc=";
  };

  propagatedBuildInputs = [ django ];

  checkInputs = [ django-modelcluster ];

  checkPhase = ''
    ${python.interpreter} runtests.py
  '';

  pythonImportsCheck = [ "permissionedforms" ];

  meta = {
    description = "Django extension for creating forms that vary according to user permissions";
    homepage = "https://github.com/wagtail/django-permissionedforms";
    changelog = "https://github.com/wagtail/django-permissionedforms/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ sephi ];
  };
})
