{
  lib,
  buildPythonPackage,
  cyrus_sasl,
  fetchFromGitHub,
  libmemcached,
  setuptools,
  zlib,
}:

buildPythonPackage rec {
  pname = "pylibmc";
  version = "1.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "lericson";
    repo = "pylibmc";
    tag = version;
    hash = "sha256-tBg8PVACkdn7GI0Pw9qbcIJ9oUisjRhM7hxrn3t+fwg=";
  };

  build-system = [ setuptools ];

  buildInputs = [
    cyrus_sasl
    libmemcached
    zlib
  ];

  pypaBuildFlags = [ "--config-setting=--build-option=--with-sasl2" ];

  # Requires an external memcached server running
  doCheck = false;

  pythonImportsCheck = [ "pylibmc" ];

  meta = {
    changelog = "https://github.com/lericson/pylibmc/releases/tag/${src.tag}";
    description = "Quick and small memcached client for Python";
    homepage = "http://sendapatch.se/projects/pylibmc/";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
