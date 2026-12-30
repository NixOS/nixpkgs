{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pylatexenc";
  version = "2.12";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "phfaist";
    repo = "pylatexenc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mjnHga7v7UmB93uSSwQ+Oras2GKjff0VJfu2uFrLRU4=";
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "pylatexenc" ];

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    description = "Simple LaTeX parser providing latex-to-unicode and unicode-to-latex conversion";
    homepage = "https://pylatexenc.readthedocs.io";
    downloadPage = "https://www.github.com/phfaist/pylatexenc/releases";
    changelog = "https://pylatexenc.readthedocs.io/en/latest/changes/";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
