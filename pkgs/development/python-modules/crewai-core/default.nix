{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  appdirs,
  cryptography,
  httpx,
  opentelemetry-api,
  opentelemetry-exporter-otlp-proto-http,
  opentelemetry-sdk,
  packaging,
  portalocker,
  pydantic,
  pyjwt,
  rich,
  tomli,

  # tests
  pytestCheckHook,
  python-dotenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "crewai-core";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.15.45";
=======
<<<<<<< HEAD
  version = "1.15.45";
=======
  version = "1.15.52";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.15.52";
=======
  version = "1.15.45";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "crewAIInc";
    repo = "crewAI";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zrZLtQr/qV79tdx0evGUxmSaGa983xc+62zCk4XjmyI=";
=======
<<<<<<< HEAD
    hash = "sha256-zrZLtQr/qV79tdx0evGUxmSaGa983xc+62zCk4XjmyI=";
=======
    hash = "sha256-lyG3w2nvFkMFccnKIC+hprQ3gcxDcNxhE3nbd3HFgDk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lyG3w2nvFkMFccnKIC+hprQ3gcxDcNxhE3nbd3HFgDk=";
=======
    hash = "sha256-zrZLtQr/qV79tdx0evGUxmSaGa983xc+62zCk4XjmyI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/lib/crewai-core";

  build-system = [ hatchling ];

  pythonRelaxDeps = [
    "opentelemetry-api"
    "opentelemetry-exporter-otlp-proto-http"
    "opentelemetry-sdk"
    "portalocker"
    "pydantic"
    "tomli"
  ];

  dependencies = [
    appdirs
    cryptography
    httpx
    opentelemetry-api
    opentelemetry-exporter-otlp-proto-http
    opentelemetry-sdk
    packaging
    portalocker
    pydantic
    pyjwt
    rich
    tomli
  ];

  pythonImportsCheck = [ "crewai_core" ];

  nativeCheckInputs = [
    pytestCheckHook
    python-dotenv
  ];

  enabledTestPaths = [
    "tests"
  ];

  disabledTests = [
    # Requires opentelemetry>=1.45
    "test_user_otlp_exporters_keep_their_logs"
  ];

  pytestFlags = [
    # Avoid loading the repository-wide conftest.py (needs many optional test deps)
    "--confcutdir=tests"
    # Drop addopts from the repository-wide pyproject.toml (xdist, socket, timeout)
    "--override-ini=addopts="
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Shared utilities for CrewAI (version, paths, user-data, telemetry, printer)";
    homepage = "https://github.com/crewAIInc/crewAI/tree/main/lib/crewai-core";
    changelog = "https://github.com/crewAIInc/crewAI/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
