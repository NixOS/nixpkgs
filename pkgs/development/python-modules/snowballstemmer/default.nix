{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  pystemmer,
}:

buildPythonPackage (finalAttrs: {
  pname = "snowballstemmer";
  version = "3.2.1";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-n7WY3Rfa/ns2eWBbQKpURS3F+tL7Z8hg//7wX2eGf+c=";
  };

  build-system = [ setuptools ];

  dependencies = [ pystemmer ];

  # No tests included
  doCheck = false;

  meta = {
    description = "16 stemmer algorithms (15 + Poerter English stemmer) generated from Snowball algorithms";
    homepage = "https://snowballstem.org/";
    changelog = "https://github.com/snowballstem/snowball/blob/v${finalAttrs.version}/NEWS";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
