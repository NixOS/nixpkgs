{
  authlib,
  buildPythonPackage,
  fetchFromGitHub,
  httpx2,
  lib,
  setuptools,
}:

buildPythonPackage rec {
  pname = "pysenz";
  version = "1.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nordicopen";
    repo = "pysenz";
    tag = "v${version}";
    hash = "sha256-EToES7VlKWy2i2uzWjkHP6JwxH8FYBKheBUf8Y8Oc0I=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'setuptools>=84.2.1' setuptools
  '';

  build-system = [ setuptools ];

  dependencies = [
    authlib
    httpx2
  ];

  pythonRelaxDeps = [ "authlib" ];

  pythonImportsCheck = [ "pysenz" ];

  # upstream has no tests
  doCheck = false;

  meta = {
    changelog = "https://github.com/nordicopen/pysenz/releases/tag/${src.tag}";
    description = "Async Typed Python package for the Chemelex (nVent) RAYCHEM SENZ RestAPI";
    homepage = "https://github.com/nordicopen/pysenz";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.dotlambda ];
  };
}
