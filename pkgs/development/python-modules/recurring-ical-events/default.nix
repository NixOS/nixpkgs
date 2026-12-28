{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  icalendar,
  python-dateutil,
  tzdata,
  x-wr-timezone,
  pytestCheckHook,
  pytz,
  restructuredtext-lint,
  pygments,
}:

buildPythonPackage (finalAttrs: {
  pname = "recurring-ical-events";
  version = "3.10.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PyCalendar";
    repo = "recurring-ical-events";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MIqmAfiUryeN9WhHm6TKAVw9wyitdh5pb711mUUX/Ss=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace 'dynamic = ["urls", "version"]' 'version = "${finalAttrs.version}"'
  '';

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    icalendar
    python-dateutil
    tzdata
    x-wr-timezone
  ];

  pythonRelaxDeps = [ "python-dateutil" ];

  nativeCheckInputs = [
    pytestCheckHook
    pytz
    restructuredtext-lint
    pygments
  ];

  pythonImportsCheck = [ "recurring_ical_events" ];

  meta = {
    changelog = "https://github.com/PyCalendar/recurring-ical-events/blob/${finalAttrs.src.tag}/docs/changelog.md";
    description = "Repeat ICalendar events by RRULE, RDATE and EXDATE";
    homepage = "https://github.com/PyCalendar/recurring-ical-events";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
