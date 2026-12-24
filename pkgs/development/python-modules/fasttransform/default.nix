{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  fastcore,
  numpy,
  plum-dispatch,
}:

buildPythonPackage (finalAttrs: {
  pname = "fasttransform";
  version = "0.0.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AnswerDotAI";
    repo = "fasttransform";
    tag = finalAttrs.version;
    hash = "sha256-08DgFIBFRAwXSFiWeXmlDG8KeQ7xTqx9X++U8rlOvGs=";
  };

  build-system = [ setuptools ];

  dependencies = [
    fastcore
    numpy
    plum-dispatch
  ];

  pythonImportsCheck = [ "fasttransform" ];

  # No tests
  doCheck = false;

  meta = {
    description = "Main building block of data pipelines in fastai";
    homepage = "https://github.com/AnswerDotAI/fasttransform";
    changelog = "https://github.com/AnswerDotAI/fasttransform/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
