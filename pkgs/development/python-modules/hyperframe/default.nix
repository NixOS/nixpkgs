{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
  h2,
  mitmproxy,
}:

buildPythonPackage (finalAttrs: {
  pname = "hyperframe";
  version = "6.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "python-hyper";
    repo = "hyperframe";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x39wvHpoGGhHt7uzB8Z4IlxBSQzGDhlCnYnZCgtFDpw=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "hyperframe" ];

  passthru.tests = {
    inherit h2 mitmproxy;
  };

  meta = {
    changelog = "https://github.com/python-hyper/hyperframe/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    description = "HTTP/2 framing layer for Python";
    homepage = "https://github.com/python-hyper/hyperframe/";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
