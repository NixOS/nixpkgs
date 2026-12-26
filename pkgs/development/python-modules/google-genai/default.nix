{
  aiohttp,
  anyio,
  buildPythonPackage,
  distro,
  fetchFromGitHub,
  google-auth,
  httpx,
  httpx2,
  lib,
  packaging,
  pillow,
  pkginfo,
  protobuf,
  pydantic,
  pyopenssl,
  pytest-asyncio,
  pytestCheckHook,
  requests,
  sentencepiece,
  setuptools,
  sniffio,
  tenacity,
  torch,
  torchvision,
  transformers,
  twine,
  typing-extensions,
  websockets,
}:

buildPythonPackage rec {
  pname = "google-genai";
  version = "3.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "googleapis";
    repo = "python-genai";
    tag = "v${version}";
    hash = "sha256-BNvqkWfg0S12pTfgDmDcRWwidlZDkYBA9ha/T+6/iLU=";
  };

  build-system = [
    packaging
    pkginfo
    setuptools
    twine
  ];

  pythonRelaxDeps = [ "tenacity" ];

  dependencies = [
    anyio
    distro
    google-auth
    httpx2
    pydantic
    requests
    sniffio
    tenacity
    typing-extensions
    websockets
  ]
  ++ google-auth.optional-dependencies.requests;

  optional-dependencies = {
    aiohttp = [ aiohttp ];
    httpx = [ httpx ];
    httpx2 = [ ];
    local-tokenizer = [
      protobuf
      sentencepiece
    ];
    local-tokenizer-transformers = optional-dependencies.local-tokenizer ++ [
      pillow
      torch
      torchvision
      transformers
    ];
    pillow = [ pillow ];
    pyopenssl = [ pyopenssl ];
  };

  pythonImportsCheck = [ "google.genai" ];

  nativeCheckInputs = [
    aiohttp
    httpx
    pillow
    pytest-asyncio
    pytestCheckHook
  ];

  # Integration tests require API replays not shipped in the source archive.
  pytestFlags = [
    "google/genai/tests/client"
    "google/genai/tests/common"
    "google/genai/tests/errors"
    "google/genai/tests/types"
  ];

  # The upstream session mock misses a request to aiplatform.googleapis.com.
  disabledTests = [ "test_aiohttp_retries_failed_request_retries_unsuccessfully_mtls" ];

  meta = {
    changelog = "https://github.com/googleapis/python-genai/blob/${src.tag}/CHANGELOG.md";
    description = "Google Generative AI Python SDK";
    homepage = "https://github.com/googleapis/python-genai";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
