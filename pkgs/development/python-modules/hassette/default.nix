{
  lib,
  aiohttp,
  aiosqlite,
  anyio,
  buildPythonPackage,
  croniter,
  cyclopts,
  deepdiff,
  fair-async-rlock,
  fastapi,
  fetchFromGitHub,
  frozendict,
  glom,
  hassette-client,
  hassette-wire,
  httpx2,
  humanize,
  jsonref,
  mergedeep,
  orjson,
  coverage,
  flaky,
  jinja2,
  packaging,
  platformdirs,
  pytest-asyncio,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  pydantic,
  pydantic-settings,
  python-dotenv,
  python-slugify,
  pyyaml,
  starlette,
  structlog,
  tenacity,
  tomli-w,
  typing-extensions,
  uv-build,
  uvicorn,
  uuid-utils,
  watchfiles,
  whenever,
}:

buildPythonPackage (finalAttrs: {
  pname = "hassette";
  version = "0.70.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NodeJSmith";
    repo = "hassette";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lbl9A3XGX8GzvIJ4m3isboK1rW7DfV5K52sWt7I0XEI=";
  };

  build-system = [ uv-build ];

  # Upstream's version constraints conflict with the versions nixpkgs ships,
  # but the packages are compatible.
  pythonRelaxDeps = [
    "cyclopts"
    "typing-extensions"
    "whenever"
  ];

  dependencies = [
    aiohttp
    aiosqlite
    anyio
    croniter
    cyclopts
    deepdiff
    fair-async-rlock
    fastapi
    frozendict
    glom
    hassette-client
    hassette-wire
    httpx2
    humanize
    jsonref
    mergedeep
    orjson
    packaging
    platformdirs
    pydantic
    pydantic-settings
    python-dotenv
    python-slugify
    starlette
    structlog
    tenacity
    tomli-w
    typing-extensions
    uuid-utils
    uvicorn
    watchfiles
    whenever
  ]
  ++ uvicorn.optional-dependencies.standard;

  nativeCheckInputs = [
    # tests/conftest.py loads tests.coverage_integrity even for non-coverage runs,
    # and it imports coverage unconditionally.
    coverage
    flaky
    jinja2
    pytest-asyncio
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    pyyaml
  ];

  # The repo's codegen tool is imported by the generating/parity tests.
  preCheck = ''
    export PYTHONPATH="$PWD/codegen/src''${PYTHONPATH:+:$PYTHONPATH}"
  '';

  # The rest of the tree is repo tooling rather than the framework: those tests
  # shell out to uv, gh and pyright, or need the npm-built SPA, Docker and
  # mkdocs.
  disabledTestPaths = [
    "tests/e2e"
    "tests/integration/test_coverage_integrity.py"
    "tests/integration/test_drift_check.py"
    "tests/integration/test_ha_dev_canary.py"
    "tests/integration/test_packaging.py"
    "tests/integration/test_seed_db.py"
    "tests/integration/web_api/test_spa_base.py"
    "tests/unit/test_addon_discovery_announce.py"
    "tests/unit/test_pyright_probe.py"
    "tests/unit/test_recording_sync_facade_generation.py"
    "tests/unit/tools"
  ];

  disabledTests = [
    # Requires pyright, which the other pyright probes also use.
    "test_pyright_narrows_numeric_sensor_state_value_but_not_sensor_state"
  ];

  disabledTestMarks = [
    "docker"
    "e2e"
    "system"
    "system_destructive"
  ];

  pythonImportsCheck = [ "hassette" ];

  meta = {
    changelog = "https://github.com/NodeJSmith/hassette/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Async framework for building Home Assistant automations";
    homepage = "https://github.com/NodeJSmith/hassette";
    license = lib.licenses.mit;
    mainProgram = "hassette";
    maintainers = with lib.maintainers; [ nimakalantar ];
  };
})
