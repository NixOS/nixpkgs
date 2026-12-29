{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  # build-system
  setuptools,

  # dependencies
  dill,
  filelock,
  fsspec,
  huggingface-hub,
  multiprocess,
  numpy,
  packaging,
  pandas,
  pyarrow,
  pyyaml,
  tqdm,
  xxhash,
}:
buildPythonPackage (finalAttrs: {
  pname = "datasets";
  version = "5.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "datasets";
    tag = finalAttrs.version;
    hash = "sha256-Qv6pFttmxfpgAfZky+dAjpZgHZLr1n1ySdrWEQnVqgM=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    dill
    filelock
    fsspec
    huggingface-hub
    multiprocess
    numpy
    packaging
    pandas
    pyarrow
    pyyaml
    tqdm
    xxhash
  ];

  # Tests require pervasive internet access
  doCheck = false;

  pythonImportsCheck = [ "datasets" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
  };

  meta = {
    description = "Open-access datasets and evaluation metrics for natural language processing";
    mainProgram = "datasets-cli";
    homepage = "https://github.com/huggingface/datasets";
    changelog = "https://github.com/huggingface/datasets/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ osbm ];
  };
})
