{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  setuptools-scm,
  unittestCheckHook,
}:

buildPythonPackage rec {
  pname = "rstr";
  version = "4.0.1";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-Sbp344jSl0dWzlaMYPcRGBEcEtlk7SnR8G+z/ePdgVk=";
  };

  pyproject = true;

  nativeBuildInputs = [
    setuptools
    setuptools-scm
  ];

  nativeCheckInputs = [ unittestCheckHook ];

  meta = {
    description = "Python library to generate random strings";
    homepage = "https://github.com/leapfrogonline/rstr";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ danc86 ];
  };
}
