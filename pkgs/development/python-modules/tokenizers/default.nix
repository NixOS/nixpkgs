{
  lib,
  linkFarm,
  fetchurl,
  buildPythonPackage,
  fetchFromGitHub,

  rustPlatform,

  # dependencies
  huggingface-hub,

  # tests
  numpy,
  pytestCheckHook,
  torch,
}:

let
  fetchTestData =
    name: hash:
    fetchurl {
      url = "https://huggingface.co/datasets/hf-internal-testing/tokenizers-test-data/resolve/main/${name}";
      inherit hash;
    };

  # The test suite downloads those files from the `hf-internal-testing/tokenizers-test-data`
  # dataset. See https://github.com/huggingface/tokenizers/blob/main/bindings/python/Makefile
  test-data = linkFarm "tokenizers-test-data" (
    lib.mapAttrs fetchTestData {
      "albert-base-v1-tokenizer.json" = "sha256-biqj1cpMaEG8NqUCgXnLTWPBKZMfoY/OOP2zjOxNKsM=";
      "bert-wiki.json" = "sha256-i533xC8J5CDMNxBjo+p6avIM8UOcui8RmGAmK0GmfBc=";
      "gpt2.json" = "sha256-hBTKuSTYubMwE/DSIcWGLzZe6b45xcK/ropanpcEeKY=";
      "llama-3-tokenizer.json" = "sha256-duSHmbCZ1DNlvSTM2OzFrtrIMXGNp4BVLwOwputEEqo=";
      "tokenizer-wiki.json" = "sha256-ipY9d5DR5nxoO6kj7rItueZ9AO5wq9+Nzr6GuEIfIBI=";
    }
  );
in
buildPythonPackage (finalAttrs: {
  pname = "tokenizers";
  version = "1.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "tokenizers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UBsA6Is1UCh6/u3Y9DEY1u/N8BlQFLo5QfWp6LlGtm4=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;
    hash = "sha256-sYCW6kImVdcyo+43cwly6BMDpOMuahre6tCuvzV94sw=";
  };

  sourceRoot = "${finalAttrs.src.name}/bindings/python";

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  dependencies = [
    huggingface-hub
  ];

  nativeCheckInputs = [
    numpy
    pytestCheckHook
    torch
  ];

  postUnpack =
    # Add data files for tests, otherwise tests attempt network access
    ''
      mkdir $sourceRoot/data
      ln -s ${test-data}/* $sourceRoot/data/
    '';

  pythonImportsCheck = [ "tokenizers" ];

  disabledTests = [
    # Require internet access
    "test_honours_the_revision"
  ];

  meta = {
    description = "Fast State-of-the-Art Tokenizers optimized for Research and Production";
    homepage = "https://github.com/huggingface/tokenizers";
    changelog = "https://github.com/huggingface/tokenizers/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = lib.platforms.unix;
  };
})
