{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  click,
  filelock,
  fsspec,
  hf-xet,
  httpx2,
  packaging,
  pyyaml,
  tqdm,
  typing-extensions,

  # optional-dependencies
  # torch
  torch,
  safetensors,
  # fastai
  fastai,
  fastcore,
  # gradio
  gradio,
  requests,
  # oauth
  authlib,
  fastapi,
  itsdangerous,
  # mcp
  mcp,

  # passthru
  nix-update-script,

  # tests
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "huggingface-hub";
  version = "2.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "huggingface";
    repo = "huggingface_hub";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2cojXJ+PnZuazQ/IgPOZJZwxUzZbIYZSwaGHZ1PS5c0=";
  };

  build-system = [ setuptools ];

  dependencies = [
    click
    filelock
    fsspec
    hf-xet
    httpx2
    packaging
    pyyaml
    tqdm
    typing-extensions
  ];

  optional-dependencies = {
    all = [
    ];
    fastai = [
      fastai
      fastcore
    ];
    gradio = [
      gradio
      requests
    ];
    hf_xet = [
      hf-xet
    ];
    mcp = [
      mcp
    ];
    oauth = [
      authlib
      fastapi
      itsdangerous
    ];
    torch = [
      torch
      safetensors
    ]
    ++ safetensors.optional-dependencies.torch;
  };

  nativeCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "version";

  pythonImportsCheck = [ "huggingface_hub" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=^v([0-9]+(?:\\.[0-9]+)+)$" ];
    };
  };

  meta = {
    description = "Download and publish models and other files on the huggingface.co hub";
    mainProgram = "hf";
    homepage = "https://github.com/huggingface/huggingface_hub";
    changelog = "https://github.com/huggingface/huggingface_hub/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      osbm
    ];
  };
})
