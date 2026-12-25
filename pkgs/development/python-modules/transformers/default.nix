{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  huggingface-hub,
  kernels,
  numpy,
  packaging,
  pyyaml,
  regex,
  safetensors,
  # tokenizers 1.x compatibility: https://github.com/huggingface/transformers/pull/49764
  tokenizers_0,
  tqdm,
  typer,

  # optional-dependencies
  # sklearn
  scikit-learn,
  # torch
  torch,
  accelerate,
  # deepspeed
  # deepspeed,
  # codecarbon
  # codecarbon,
  # retrieval
  faiss,
  datasets,
  # ja
  fugashi,
  ipadic,
  sudachipy,
  # sudachidict_core,
  # unidic_lite,
  unidic,
  # rhoknp,
  # sagemaker
  sagemaker,
  # optuna
  optuna,
  # ray
  ray,
  # serving
  openai,
  pydantic,
  uvicorn,
  fastapi,
  starlette,
  rich,
  # audio
  torchaudio,
  soundfile,
  soxr,
  # vision
  pillow,
  # timm
  timm,
  # torch-vision
  torchvision,
  # video
  av,
  # num2words
  num2words,
  # sentencepiece
  sentencepiece,
  protobuf,
  # tiktoken
  tiktoken,
  blobfile,
  # mistral-common
  mistral-common,
  # chat_template
  jinja2,
  # quality
  ruff,
  gitpython,
  urllib3,
  libcst,
  # opentelemetry
  opentelemetry-api,
  opentelemetry-exporter-otlp,
  opentelemetry-sdk,
}:

buildPythonPackage (finalAttrs: {
  pname = "transformers";
  version = "5.27.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "transformers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UB1IoESLyk5y36ghjG7jCWLvs5k/7rlIybh6XYPB/88=";
  };

  build-system = [ setuptools ];

  dependencies = [
    huggingface-hub
    kernels
    numpy
    packaging
    pyyaml
    regex
    safetensors
    tokenizers_0
    tqdm
    typer
  ];

  optional-dependencies = lib.fix (self: {
    ja = [
      fugashi
      ipadic
      # unidic_lite
      unidic
      # rhoknp
      sudachipy
      # sudachidict_core
    ];
    sklearn = [ scikit-learn ];
    torch = [
      torch
      accelerate
      kernels
    ];
    accelerate = [ accelerate ];
    retrieval = [
      faiss
      datasets
    ];
    sagemaker = [ sagemaker ];
    deepspeed = [
      # deepspeed
    ]
    ++ self.accelerate;
    optuna = [ optuna ];
    ray = [ ray ] ++ ray.optional-dependencies.tune;
    kernels = [ kernels ];
    codecarbon = [
      # codecarbon
    ];
    integrations = self.kernels ++ self.optuna ++ self.codecarbon ++ self.ray;
    serving = [
      openai
      pydantic
      uvicorn
      fastapi
      starlette
      rich
    ]
    ++ self.torch;
    audio = [
      torchaudio
      soundfile
      soxr
    ];
    vision = [
      torchvision
      pillow
    ];
    timm = [ timm ];
    video = [ av ];
    num2words = [ num2words ];
    sentencepiece = [
      sentencepiece
      protobuf
    ];
    tiktoken = [
      tiktoken
      blobfile
    ];
    mistral-common = [ mistral-common ] ++ mistral-common.optional-dependencies.image;
    chat-template = [
      jinja2
    ];
    quality = [
      datasets
      ruff
      gitpython
      urllib3
      libcst
      rich
    ];
    docs = [
      # hf-docs-builder
    ];
    benchmark = [
      # optimum-benchmark
    ];
    open-telemetry = [
      opentelemetry-api
      opentelemetry-exporter-otlp
      opentelemetry-sdk
    ];
  });

  # Many tests require internet access.
  doCheck = false;

  pythonImportsCheck = [ "transformers" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
  };

  meta = {
    homepage = "https://github.com/huggingface/transformers";
    description = "Natural Language Processing for TensorFlow 2.0 and PyTorch";
    mainProgram = "transformers-cli";
    changelog = "https://github.com/huggingface/transformers/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      GaetanLepage
      pashashocky
      happysalada
    ];
  };
})
