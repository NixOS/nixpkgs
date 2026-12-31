{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
  zope-testing,
}:

buildPythonPackage rec {
  pname = "zc-lockfile";
  version = "4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zopefoundation";
    repo = "zc.lockfile";
    tag = version;
    hash = "sha256-cENCPzkqUvKoERBqlUXKuKcww8Z50B82miaJScKlyNg=";
  };

  pythonRelaxBuildSystem = [ "setuptools" ];

  build-system = [ setuptools ];

  pythonImportsCheck = [ "zc.lockfile" ];

  nativeCheckInputs = [
    pytestCheckHook
    zope-testing
  ];

  enabledTestPaths = [ "src/zc/lockfile/tests.py" ];

  pythonNamespaces = [ "zc" ];

  meta = {
    description = "Inter-process locks";
    homepage = "https://github.com/zopefoundation/zc.lockfile";
    changelog = "https://github.com/zopefoundation/zc.lockfile/blob/${version}/CHANGES.rst";
    license = lib.licenses.zpl21;
    maintainers = [ ];
  };
}
