{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch2,
  gitUpdater,
  pyprojectVersionPatchHook,
  pythonOlder,
  hatch-vcs,
  hatchling,
  python-dateutil,
  typing-extensions,
  tzdata,
  pytestCheckHook,
  pytz,
}:

buildPythonPackage (finalAttrs: {
  pname = "icalendar";
  version = "7.3.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "PyCalendar";
    repo = "icalendar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6fvSrE1P4wMT8eJH5I7rcE3P7tGlBVNHaYwfvCPEJ6c=";
  };

  patches = [
    # https://github.com/PyCalendar/icalendar/pull/1661
    (fetchpatch2 {
      name = "warn-on-cached-tzid-guess.patch";
      url = "https://github.com/PyCalendar/icalendar/commit/0213619845d5ff2525de409d70dd40c0fe1d5f1f.patch?full_index=1";
      hash = "sha256-dkzQp3nsKqdDR2sACe8imYvJyNVJzBfFXpE4gXv5oiY=";
    })
  ];

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  dependencies = [
    python-dateutil
    tzdata
  ]
  ++ lib.optionals (pythonOlder "3.13") [
    # typing.TypeIs arrived in Python 3.13.
    typing-extensions
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytz
  ];

  pythonImportsCheck = [ "icalendar" ];

  disabledTests = [
    # AssertionError: assert {'Atlantic/Jan_Mayen'} == {'Arctic/Longyearbyen'}
    "test_dateutil_timezone_is_matched_with_tzname"
    "test_docstring_of_python_file"
  ];

  enabledTestPaths = [ "src/icalendar" ];

  passthru.updateScript = gitUpdater {
    rev-prefix = "v";
    allowedVersions = "^[0-9.]+$";
  };

  meta = {
    description = "Parser/generator of iCalendar files";
    homepage = "https://github.com/collective/icalendar";
    changelog = "https://github.com/collective/icalendar/blob/${finalAttrs.src.rev}/CHANGES.rst";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ iamanaws ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "icalendar";
  };
})
