{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  markdown,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-markdown-math";
  version = "0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mitya57";
    repo = "python-markdown-math";
    tag = finalAttrs.version;
    hash = "sha256-mNea/gk6WHpdEbkt11QYRyrKFwgYlKbssCO4TDrNIy0=";
  };

  build-system = [ setuptools ];

  dependencies = [ markdown ];

  meta = {
    description = "Math extension for Python-Markdown";
    homepage = "https://github.com/mitya57/python-markdown-math";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ klntsky ];
  };
})
