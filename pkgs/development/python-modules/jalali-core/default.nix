{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "jalali-core";
  version = "1.0.1";
  pyproject = true;

  src = fetchPypi {
    pname = "jalali_core";
    inherit (finalAttrs) version;
    hash = "sha256-mA6NlIXhiPXUOWxYbotvgekmr2/u8jJa9C8+BynEa+M=";
  };

  build-system = [ setuptools ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "jalali_core" ];

  meta = {
    description = "Module to convert Gregorian to Jalali and inverse dates";
    homepage = "https://pypi.org/project/jalali-core/";
    license = lib.licenses.lgpl2Only;
    maintainers = with lib.maintainers; [ fab ];
  };
})
