{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  accelerate,
  datasets,
  huggingface-hub,
  jinja2,
  numpy,
  packaging,
  pandas,
  psutil,
  pyarrow,
  pyyaml,
  torch,
  transformers,
}:

buildPythonPackage (finalAttrs: {
  pname = "trl";
  version = "1.20.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "trl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3az5mKsRZxMfD67WuPJwGg+Y6z7i+3Am77kyya41N0U=";
  };

  build-system = [ setuptools ];

  dependencies = [
    accelerate
    datasets
    huggingface-hub
    jinja2
    numpy
    packaging
    pandas
    psutil
    pyarrow
    pyyaml
    torch
    transformers
  ];

  # Many tests require internet access.
  doCheck = false;

  pythonImportsCheck = [ "trl" ];

  meta = {
    description = "Train transformer language models with reinforcement learning";
    homepage = "https://github.com/huggingface/trl";
    changelog = "https://github.com/huggingface/trl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hoh ];
  };
})
