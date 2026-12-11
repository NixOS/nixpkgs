{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  hatch-fancy-pypi-readme,

  # dependencies
  httpx,
  pydantic,
  typing-extensions,
  anyio,
  distro,
  sniffio,
  aiohttp,
  httpx-aiohttp,

  # optional dependencies
  datasets,
  numpy,
  requests,
  tiktoken,
  # tinker -- not packaged yet
  torch,
  transformers,
  wandb,

  # tests
  dirty-equals,
  pytest-asyncio,
  pytestCheckHook,
  respx,
  time-machine,
}:

buildPythonPackage (finalAttrs: {
  pname = "fireworks-ai";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.40";
=======
<<<<<<< HEAD
  version = "1.2.40";
=======
  version = "1.2.44";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.44";
=======
  version = "1.2.40";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fw-ai-external";
    repo = "python-sdk";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-wuO8TuKmohJ+esmp1VxaCaL/6S3Nj+X6Y5wL3GkyJAo=";
=======
<<<<<<< HEAD
    hash = "sha256-wuO8TuKmohJ+esmp1VxaCaL/6S3Nj+X6Y5wL3GkyJAo=";
=======
    hash = "sha256-4jsArtUnpzfWo9ksvOlOc6LIY+oUPvSIpshbsbTthyk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-4jsArtUnpzfWo9ksvOlOc6LIY+oUPvSIpshbsbTthyk=";
=======
    hash = "sha256-wuO8TuKmohJ+esmp1VxaCaL/6S3Nj+X6Y5wL3GkyJAo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.26.3" "hatchling>=1.26.3"
  '';

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
  ];

  pythonRelaxDeps = [ "pydantic" ];

  dependencies = [
    aiohttp
    anyio
    distro
    httpx
    httpx-aiohttp
    pydantic
    sniffio
    typing-extensions
  ];

  optional-dependencies = {
    training-sdk = [
      # tinker is not available in nixpkgs
      requests
    ];
    training = [
      datasets
      numpy
      tiktoken
      torch
      transformers
      wandb
    ]
    ++ finalAttrs.passthru.optional-dependencies.training-sdk;
  };

  nativeCheckInputs = [
    dirty-equals
    pytest-asyncio
    pytestCheckHook
    respx
    time-machine
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pytestFlags = [
    # ResourceWarning: Unclosed client session <aiohttp.client.ClientSession object at 0x7ffff1d48ec0>
    "-Wignore::ResourceWarning"
  ];

  disabledTests = [
    # httpx.TimeoutException: Test timeout error
    "test_retrying_timeout_errors_doesnt_leak"
  ];

  pythonImportsCheck = [
    "fireworks"
  ];

  meta = {
    description = "Client library for Fireworks.ai";
    homepage = "https://github.com/fw-ai-external/python-sdk";
    changelog = "https://github.com/fw-ai-external/python-sdk/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sarahec ];
  };
})
