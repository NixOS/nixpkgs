{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  huggingface-hub,
  pyarrow,
  pyyaml,
  torch,

  # optional-dependencies
  transformers,

  # tests
  docutils,
  peft,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "venngram";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "speediedan";
    repo = "venngram";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4AUggsDDtQp4tvT1BABC46yK1b+z5pUnyTPWOpT9Ggc=";
  };

  # pyarrow 24 infers hive partitions (`kind=...`) from the path of a single file, clashing with the
  # file's own `kind` column: "ArrowTypeError: Unable to merge: Field kind has incompatible types"
  postPatch = ''
    substituteInPlace src/venngram/registry.py \
      --replace-fail \
        "pq.read_table(path)" \
        "pq.read_table(path, partitioning=None)"
    substituteInPlace tests/test_schema_evolution.py \
      --replace-fail \
        "pq.read_table(part)" \
        "pq.read_table(part, partitioning=None)"
  '';

  build-system = [ setuptools ];

  dependencies = [
    huggingface-hub
    pyarrow
    pyyaml
    torch
  ];

  optional-dependencies = {
    hf = [ transformers ];
  };

  pythonImportsCheck = [ "venngram" ];

  nativeCheckInputs = [
    docutils
    peft
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Set-algebraic protocol for model addressing";
    homepage = "https://github.com/speediedan/venngram";
    changelog = "https://github.com/speediedan/venngram/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
