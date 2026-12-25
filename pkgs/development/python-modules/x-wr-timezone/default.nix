{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  click,
  icalendar,
  tzdata,
  pytestCheckHook,
  restructuredtext-lint,
  pygments,
  pytz,
  pytest-click,
}:

buildPythonPackage (finalAttrs: {
  pname = "x-wr-timezone";
  version = "3.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PyCalendar";
    repo = "x-wr-timezone";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Pm3ePp0H1i+SqqwP/tPneMIrqEM9Ef9pyYI12ho7En8=";
  };

  build-system = [ setuptools ];

  dependencies = [
    click
    icalendar
    tzdata
  ];

  nativeCheckInputs = [
    pytestCheckHook
    restructuredtext-lint
    pygments
    pytz
    pytest-click
  ];

  preCheck = ''
    export PATH=$out/bin:$PATH
  '';

  pythonImportsCheck = [ "x_wr_timezone" ];

  meta = {
    changelog = "https://github.com/PyCalendar/x-wr-timezone/blob/${finalAttrs.src.tag}/README.rst#changelog";
    description = "Convert calendars using X-WR-TIMEZONE to standard ones";
    homepage = "https://github.com/PyCalendar/x-wr-timezone";
    license = lib.licenses.lgpl3Plus;
    mainProgram = "x-wr-timezone";
    maintainers = with lib.maintainers; [ dotlambda ];
    teams = with lib.teams; [ ngi ];
  };
})
