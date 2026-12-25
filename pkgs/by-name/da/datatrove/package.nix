{
  lib,
  fetchFromGitHub,
  python3Packages,
  writableTmpDirAsHomeHook,
}:
let
  # Avoid warcio's own test-only wsgiprox -> certauth dependency chain during
  # strict top-level evaluation. Its runtime dependencies are unchanged.
  warcioWithoutTests = python3Packages.warcio.overridePythonAttrs (_: {
    doCheck = false;
  });
in
python3Packages.buildPythonPackage (finalAttrs: {
  pname = "datatrove";
  version = "0.11.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "datatrove";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Xfi6NoW90+avsYqyURSDx2OMkhDHGVQcLhIWe5A6jUA=";
  };

  # Adapt string hashing to xxhash 4 while preserving xxhash 3 digests.
  # https://github.com/huggingface/datatrove/pull/519
  patches = [ ./xxhash-4.patch ];

  pythonRelaxDeps = [ "xxhash" ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    dill
    fsspec
    huggingface-hub
    humanize
    loguru
    multiprocess
    numpy
    tqdm
  ];

  optional-dependencies = with python3Packages; {
    cli = [ rich ];
    io = [
      datasets
      faust-cchardet
      orjson
      pyarrow
      python-magic
      warcioWithoutTests
      zstandard
    ];
    s3 = [ s3fs ];
    processing = [
      fasteners
      ftfy
      nltk
      pyahocorasick
      regex
      tldextract
      # datatrove 0.11.0 uses the legacy 0.x encoding API.
      tokenizers_0
      xxhash
    ];
  };

  nativeCheckInputs =
    with python3Packages;
    [
      aiofiles
      aiohttp
      aiosqlite
      boto3
      httpx
      hypothesis
      moto
      pandas
      pytest-rerunfailures
      pytest-timeout
      pytest-xdist
      pytestCheckHook
      pyyaml
      spacy
    ]
    ++ [ writableTmpDirAsHomeHook ]
    ++ moto.optional-dependencies.s3
    ++ moto.optional-dependencies.server
    ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # Match upstream CI and prevent Jobs tests from sharing temporary logs across workers.
  pytestFlags = [
    "--dist"
    "loadfile"
  ];

  disabledTests = [
    # Require downloading datasets from the Hugging Face Hub.
    "test_adapter_reader"
    "test_read_dataset"
    "test_read_streaming_dataset"
    "test_sharding"

    # Require downloading unigram frequencies.
    "test_unigram_prob"

    # Require downloading the default gpt2 tokenizer.
    "test_counter_chain"
    "test_count_eos_token_adds_one"
    "test_token_counter"

    # Require downloading a FastText language-identification model.
    "test_lang_stats"
  ];

  disabledTestPaths = [
    # The Ray extra is not declared.
    "tests/executor/test_ray.py"

    # Require downloading the default gpt2 tokenizer.
    "tests/pipeline/dedup/test_exact_substrings.py"
    "tests/pipeline/tokens/test_tokenization.py"

    # Require the multilingual extra and external tokenizer models.
    "tests/pipeline/tokens/test_word_tokenizers.py"
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "datatrove" ];

  meta = {
    description = "HuggingFace library to process and filter large amounts of webdata";
    homepage = "https://github.com/huggingface/datatrove";
    changelog = "https://github.com/huggingface/datatrove/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ luftmensch-luftmensch ];
    platforms = lib.platforms.all;
  };
})
