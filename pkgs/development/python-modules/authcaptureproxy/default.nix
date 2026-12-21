{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  poetry-core,

  # dependencies
  aiohttp,
  beautifulsoup4,
  httpx,
  multidict,
  typer,
  yarl,

  # tests
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "authcaptureproxy";
  version = "1.3.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "alandtse";
    repo = "auth_capture_proxy";
    tag = "v${version}";
    hash = "sha256-8R2CEj0Iqnr8tAEjV+N3J4rY2poWdayBjEhbTbpAwYg=";
  };

  patches = [
    # fix tests for aiohttp 3.14
    ./aiohttp-comp.diff
  ];

  build-system = [ poetry-core ];

  dependencies = [
    aiohttp
    beautifulsoup4
    httpx
    multidict
    typer
    yarl
  ];

  pythonRelaxDeps = [ "multidict" ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTests = [
    # test fails with frequency 1/200
    # https://github.com/alandtse/auth_capture_proxy/issues/25
    "test_return_timer_countdown_refresh_html"
    # AttributeError: 'NoneType' object has no attribute 'get'
    "test_replace_empty_action_urls"
    # AttributeError: 'MockProtocol' object has no attribute 'resume_reading'
    "test_cross_request_header_contamination"
    "test_json_parsing"
  ];

  pythonImportsCheck = [ "authcaptureproxy" ];

  meta = {
    changelog = "https://github.com/alandtse/auth_capture_proxy/releases/tag/v${version}";
    description = "Proxy to capture authentication information from a webpage";
    mainProgram = "auth_capture_proxy";
    homepage = "https://github.com/alandtse/auth_capture_proxy";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      graham33
      hexa
    ];
  };
}
