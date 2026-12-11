{
  lib,
  aiohttp,
  aresponses,
  asyncclick,
  buildPythonPackage,
  coloredlogs,
  fetchFromGitHub,
  pydantic,
  pygments,
  pytest-asyncio,
  pytestCheckHook,
  pyyaml,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "skoda-public-api";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.5.0";
=======
<<<<<<< HEAD
  version = "1.5.0";
=======
  version = "1.6.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.6.0";
=======
  version = "1.5.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mobility-lab-vsb";
    repo = "skoda-public-api";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-DHK9XgJrp6Z5l3efgiFa0UiKj7YNOA+2pyemNKqXnqQ=";
=======
<<<<<<< HEAD
    hash = "sha256-DHK9XgJrp6Z5l3efgiFa0UiKj7YNOA+2pyemNKqXnqQ=";
=======
    hash = "sha256-RJDYAyKr42FJ/ZVVOXzukaNHHJPwXtzI20AxU1Jyskg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-RJDYAyKr42FJ/ZVVOXzukaNHHJPwXtzI20AxU1Jyskg=";
=======
    hash = "sha256-DHK9XgJrp6Z5l3efgiFa0UiKj7YNOA+2pyemNKqXnqQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    pydantic
  ]
  # Upstream always installs the skodactl entry point.
  ++ finalAttrs.passthru.optional-dependencies.cli;

  optional-dependencies.cli = [
    asyncclick
    coloredlogs
    pygments
    pyyaml
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytestCheckHook
  ];

  # These tests call the live Škoda test API.
  disabledTestPaths = [ "tests/ci_cd_tests/test_api_client.py" ];

  pythonImportsCheck = [ "skoda_public_api.api_layer.open_api_client" ];

  meta = {
    description = "Asynchronous Python library for the Škoda public API";
    homepage = "https://github.com/mobility-lab-vsb/skoda-public-api";
    changelog = "https://github.com/mobility-lab-vsb/skoda-public-api/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
    mainProgram = "skodactl";
  };
})
