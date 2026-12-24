{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  setuptools,
  sphinx,
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "sphinx-llms-txt";
  version = "0.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jdillard";
    repo = "sphinx-llms-txt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/DJYWj7JsilvA2AG2t/wPGdlZ5zlZ+7ej3SxQ1qtdfM=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    sphinx
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "sphinx_llms_txt" ];

  meta = {
    description = "llms.txt generator for Sphinx";
    homepage = "https://github.com/jdillard/sphinx-llms-txt";
    changelog = "https://github.com/jdillard/sphinx-llms-txt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ felbinger ];
  };
})
