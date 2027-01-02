{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch2,

  # build-system
  hatchling,

  # dependencies
  attrs,
  argcomplete,
  colorlog,
  dependency-groups,
  humanize,
  jinja2,
  packaging,
  tomli,

  # tests
  pytestCheckHook,
  writableTmpDirAsHomeHook,

  # passthru
  tox,
  uv,
  virtualenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "nox";
  version = "2026.10.20";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wntrblm";
    repo = "nox";
    tag = finalAttrs.version;
    hash = "sha256-c845eFRmSLvkQet6sUM9fsRUdr+LoGkMj25LFAWeIuw=";
  };

  patches = [
    (fetchpatch2 {
      url = "https://github.com/wntrblm/nox/commit/a83055e377388ea27cf18f571a6ebbeeaf46ffb3.patch?full_index=1";
      hash = "sha256-h0uHnoHLhIHeu3SaaJDW2MiZ32uxDiqrfDt8eX2HR+Y=";
    })
  ];

  build-system = [ hatchling ];

  dependencies = [
    argcomplete
    attrs
    colorlog
    dependency-groups
    humanize
    packaging
    virtualenv
  ];

  optional-dependencies = {
    tox-to-nox = [
      jinja2
      tox
    ];
    uv = [ uv ];
  };

  nativeCheckInputs = [
    pytestCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "nox" ];

  disabledTests = [
    # Assertion errors
    "test_uv"
    # Test requires network access
    "test_noxfile_script_mode_url_req"
    # Don't test CLI mode
    "test_noxfile_script_mode"
    "test_get_dependencies"
  ];

  disabledTestPaths = [
    # AttributeError: module 'tox.config' has...
    "tests/test_tox_to_nox.py"
  ];

  meta = {
    description = "Flexible test automation for Python";
    homepage = "https://nox.thea.codes/";
    changelog = "https://github.com/wntrblm/nox/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      doronbehar
      fab
    ];
  };
})
