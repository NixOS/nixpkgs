{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  fastcore,
  numpy,
  ipython,
  python-fasthtml,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastprogress";
  version = "1.1.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AnswerDotAI";
    repo = "fastprogress";
    tag = finalAttrs.version;
    hash = "sha256-Hs0XYNz0WeGVG5Evb1bJlfwquk9bVrYESOO6rZCCBAk=";
  };

  build-system = [ setuptools ];

  dependencies = [
    fastcore
    numpy
    ipython
    python-fasthtml
  ];

  # no real tests
  doCheck = false;
  pythonImportsCheck = [ "fastprogress" ];

  meta = {
    homepage = "https://github.com/AnswerDotAI/fastprogress";
    changelog = "https://github.com/AnswerDotAI/fastprogress/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Simple and flexible progress bar for Jupyter Notebook and console";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ris ];
  };
})
