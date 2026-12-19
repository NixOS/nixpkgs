{
  lib,
  buildPythonPackage,
  fetchPypi,
  watchman,
}:

buildPythonPackage rec {
  pname = "pywatchman";
  version = "4.0.1";
  format = "setuptools";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-9hC1uBya9ohjxZXHGoijeJBXCX+fuI1k1ARWjmWje8M=";
  };

  postPatch = ''
    substituteInPlace pywatchman/__init__.py \
      --replace "'watchman'" "'${watchman}/bin/watchman'"
  '';

  # No tests in archive
  doCheck = false;

  meta = {
    description = "Watchman client for Python";
    homepage = "https://facebook.github.io/watchman/";
    license = lib.licenses.bsd3;
  };
}
