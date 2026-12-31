{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  versioneer,
  numpy,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "bottleneck";
  version = "1.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pydata";
    repo = "bottleneck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tQ/u7oEcE92P2OoLFPNgc/YwLb/1rN9jbPgMwONkeLY=";
  };

  build-system = [
    setuptools
    versioneer
  ];

  dependencies = [ numpy ];

  nativeCheckInputs = [ pytestCheckHook ];

  preCheck = "pushd $out";
  postCheck = "popd";

  pythonImportsCheck = [ "bottleneck" ];

  meta = {
    description = "Fast NumPy array functions";
    homepage = "https://github.com/pydata/bottleneck";
    license = lib.licenses.bsd2;
    maintainers = [ ];
  };
})
