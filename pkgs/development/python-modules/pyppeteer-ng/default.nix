{
  lib,
  aenum,
  aiohttp,
  appdirs,
  buildPythonPackage,
  nix-update-script,
  certifi,
  diff-match-patch,
  fetchFromGitHub,
  ordered-set,
  pillow,
  pixelmatch,
  poetry-core,
  pyee,
  pytestCheckHook,
  syncer,
  tqdm,
  typing-extensions,
  typing-inspect,
  urllib3,
  websockets,
}:

buildPythonPackage rec {
  pname = "pyppeteer-ng";
  version = "2.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dgtlmoon";
    repo = "pyppeteer-ng";
    tag = version;
    hash = "sha256-whCTTpQGT5GtXSS42HHmucNOq9rcZsKKxge3GD0OT/I=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'requires = ["poetry>=0.12"]' 'requires = ["poetry-core"]' \
      --replace-fail 'build-backend = "poetry.masonry.api"' 'build-backend = "poetry.core.masonry.api"'

    # conftest.py picks a free localhost port on import, which fails in the Darwin
    # sandbox. Nothing uses the port.
    substituteInPlace tests/conftest.py \
      --replace-fail '_port = get_free_port()' ""
  '';

  nativeBuildInputs = [ poetry-core ];

  pythonRelaxDeps = [
    "aenum"
    "typing_inspect"
  ];

  propagatedBuildInputs = [
    aenum
    appdirs
    certifi
    ordered-set
    pillow
    pyee
    tqdm
    typing-inspect
    typing-extensions
    urllib3
    websockets
  ];

  nativeCheckInputs = [
    aiohttp
    diff-match-patch
    pixelmatch
    syncer
    pytestCheckHook
  ];

  disabledTestPaths = [
    # Requires a browser
    "tests/test_abnormal_crash.py"
    "tests/test_accessibility.py"
    "tests/test_browser.py"
    "tests/test_browser_context.py"
    "tests/test_browser_fetcher.py"
    "tests/test_bugs_and_leaks.py"
    "tests/test_click.py"
    "tests/test_connection.py"
    "tests/test_console_cost.py"
    "tests/test_context_manager.py"
    "tests/test_coverage.py"
    "tests/test_demanding_pages.py"
    "tests/test_dialog.py"
    "tests/test_element_handle.py"
    "tests/test_emulation.py"
    "tests/test_execution_context.py"
    "tests/test_frame.py"
    "tests/test_input.py"
    "tests/test_jshandle.py"
    "tests/test_keyboard.py"
    "tests/test_keyboard_layout.py"
    "tests/test_launcher.py"
    "tests/test_mouse.py"
    "tests/test_navigation.py"
    "tests/test_page.py"
    "tests/test_protocol_timeout.py"
    "tests/test_pyppeteer.py"
    "tests/test_queryselector.py"
    "tests/test_requestinterception.py"
    "tests/test_screenshot.py"
    "tests/test_screenshot_options.py"
    "tests/test_target.py"
    "tests/test_touchscreen.py"
    "tests/test_tracing.py"
    "tests/test_worker.py"
  ];

  pythonImportsCheck = [ "pyppeteer" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Headless chrome/chromium automation library (unofficial port of puppeteer)";
    mainProgram = "pyppeteer-install";
    homepage = "https://github.com/dgtlmoon/pyppeteer-ng";
    changelog = "https://github.com/dgtlmoon/pyppeteer-ng/blob/${version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ thanegill ];
  };
}
