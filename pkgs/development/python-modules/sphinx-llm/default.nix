{
  lib,
  fetchFromGitHub,
  fetchPypi,
  fastcore,
  mistletoe,
  setuptools,
  buildPythonPackage,
  hatchling,
  hatch-vcs,
  docutils,
  markdown-it-py,
  sphinx,
  sphinx-markdown-builder,
  httpx,
  myst-parser,
  openai,
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "sphinx-llm";
  version = "1.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "sphinx-llm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fJ1knfg4O87GI7Xri0474UvOjCreVsjvGhbPHEPNV90=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    docutils
    markdown-it-py
    sphinx
    sphinx-markdown-builder
  ];

  optional-dependencies.gen = [ openai ];

  nativeCheckInputs = [
    (buildPythonPackage rec {
      pname = "llms-txt";
      version = "0.0.6";
      pyproject = true;
      src = fetchPypi {
        pname = "llms_txt";
        inherit version;
        hash = "sha256-N1wXQIqEaGOe+6b6wiNVsK08u02iCvL/ou6UoGZpoVc=";
      };
      build-system = [ setuptools ];
      dependencies = [
        fastcore
        httpx
        mistletoe
      ];
      pythonImportsCheck = [ "llms_txt" ];
      meta.license = lib.licenses.asl20;
    })
    httpx
    myst-parser
    openai
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "sphinx_llm.txt"
    "sphinx_llm.docref"
  ];

  meta = {
    description = "LLM extensions for Sphinx Documentation";
    homepage = "https://github.com/NVIDIA/sphinx-llm";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ benley ];
  };
})
