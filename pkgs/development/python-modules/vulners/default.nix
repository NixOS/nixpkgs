{
  lib,
  brotli,
  buildPythonPackage,
  fastmcp,
  fetchFromGitHub,
  h2,
  httpx,
  ijson,
  isal,
<<<<<<< HEAD
<<<<<<< HEAD
  nix-update-script,
  opentelemetry-api,
  orjson,
=======
<<<<<<< HEAD
  nix-update-script,
  opentelemetry-api,
  orjson,
=======
  meteorjson,
  nix-update-script,
  opentelemetry-api,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  meteorjson,
  nix-update-script,
  opentelemetry-api,
=======
  nix-update-script,
  opentelemetry-api,
  orjson,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pydantic,
  pytest-asyncio,
  pytestCheckHook,
  respx,
  stream-unzip,
  typing-extensions,
  typing-inspection,
  uv-build,
  zstandard,
}:

buildPythonPackage (finalAttrs: {
  pname = "vulners";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.5.0";
=======
<<<<<<< HEAD
  version = "4.5.0";
=======
  version = "4.6.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.6.1";
=======
  version = "4.5.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "vulnersCom";
    repo = "api";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-QA7kcSytvcifF2Tyor4BfcAPGqizP4Fq0s9XDhzYr8k=";
=======
<<<<<<< HEAD
    hash = "sha256-QA7kcSytvcifF2Tyor4BfcAPGqizP4Fq0s9XDhzYr8k=";
=======
    hash = "sha256-4Ntv7mTAR2AGyXYDTrwXQfLkLGOrEtshWR+CppI2acg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-4Ntv7mTAR2AGyXYDTrwXQfLkLGOrEtshWR+CppI2acg=";
=======
    hash = "sha256-QA7kcSytvcifF2Tyor4BfcAPGqizP4Fq0s9XDhzYr8k=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build>=0.13.1,<0.14" "uv_build"
  '';

  pythonRelaxDeps = [
    "brotli"
    "h2"
    "typing-inspection"
  ];

  build-system = [ uv-build ];

  dependencies = [
    brotli
    h2
    httpx
    ijson
    isal
<<<<<<< HEAD
<<<<<<< HEAD
    orjson
=======
<<<<<<< HEAD
    orjson
=======
    meteorjson
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    meteorjson
=======
    orjson
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pydantic
    stream-unzip
    typing-extensions
    typing-inspection
    zstandard
  ];

  optional-dependencies = {
    mcp = [
      fastmcp
    ];
    otel = [
      opentelemetry-api
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
    respx
  ];

  pythonImportsCheck = [ "vulners" ];

  disabledTestPaths = [
    # Smoke tests are failing
    "tests/test_smoke.py"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Python SDK for the Vulners vulnerability-intelligence API";
    homepage = "https://github.com/vulnersCom/api";
    changelog = "https://github.com/vulnersCom/api/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
