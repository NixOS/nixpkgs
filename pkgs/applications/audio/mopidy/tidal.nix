{
  lib,
  python3Packages,
  fetchFromGitHub,
  mopidy,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "Mopidy-Tidal";
  version = "0.3.14";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "EbbLabs";
    repo = "mopidy-tidal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eJq9sm5J8tJ4qg8PZxDKCLSnccl2KVpIhsPehiP6RT0=";
  };

  build-system = [ python3Packages.uv-build ];

  dependencies = [
    mopidy
    python3Packages.tidalapi
  ];

  nativeCheckInputs = with python3Packages; [
    httpx
    pytest-asyncio
    pytest-cases
    pytest-cov-stub
    pytest-httpserver
    pytest-mock
    pytestCheckHook
    trustme
  ];

  # the playback proxy tests bind to localhost
  __darwinAllowLocalNetworking = true;

  enabledTestPaths = [ "tests/" ];

  meta = {
    # The extension does not support Mopidy 4's Pydantic-based models yet.
    broken = true;
    description = "Mopidy extension for playing music from Tidal";
    homepage = "https://github.com/EbbLabs/mopidy-tidal";
    changelog = "https://github.com/EbbLabs/mopidy-tidal/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
