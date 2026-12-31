{
  lib,
  buildPythonPackage,
  fetchPypi,
  cython,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
  pytest-xdist,
}:

buildPythonPackage (finalAttrs: {
  pname = "cyseq";
  version = "0.1.4";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-7ZPZDEfyE37ky3CJ9jRbFknWP4ZHBzbpB2I4LJdfuo0=";
  };

  dontConfigure = true;

  build-system = [
    cython
    setuptools
    setuptools-scm
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
  ];

  # Prevent pytest from importing the uncompiled source tree instead of the installed Cython extension
  preCheck = ''
    rm -rf src
  '';

  pythonImportsCheck = [ "cyseq" ];

  meta = {
    description = "Cython version of ScanCode-toolkit's licensedcode.seq";
    homepage = "https://github.com/aboutcode-org/cyseq";
    changelog = "https://github.com/aboutcode-org/cyseq/blob/v${finalAttrs.version}/CHANGELOG.rst";
    license = lib.licenses.asl20;
    maintainers = [ ];
    teams = with lib.teams; [ ngi ];
  };
})
