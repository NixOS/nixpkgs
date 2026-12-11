{
  aiohttp,
  aiohttp-sse-client2,
  aresponses,
  awesomeversion,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  lib,
  mashumaro,
  pytest-asyncio,
  pytest9_1CheckHook,
  syrupy,
}:

buildPythonPackage rec {
  pname = "pysmlight";
  version = "0.6.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "smlight-tech";
    repo = "pysmlight";
    tag = "v${version}";
    hash = "sha256-p+FDfrg+47PAR+DVtJZHe38Fsc2zjMfuMR9EWUc0FOs=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    aiohttp
    aiohttp-sse-client2
    awesomeversion
    mashumaro
  ];

  pythonImportsCheck = [ "pysmlight" ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    # AttributeError: 'FixtureManager' object has no attribute '_arg2fixturedefs'...
    pytest9_1CheckHook
    syrupy
  ];

  disabledTests = [
    # snapshot formatting changed
    "test_info_device_info"
    "test_info_device_mr_info"
    "test_ultima_info"
    "test_info_sensors"
    "test_ultima_sensors"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    changelog = "https://github.com/smlight-tech/pysmlight/releases/tag/${src.tag}";
    description = "Library implementing API control of the SMLIGHT SLZB-06 LAN Coordinators";
    homepage = "https://github.com/smlight-tech/pysmlight";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
