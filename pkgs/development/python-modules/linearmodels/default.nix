{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  cython,
  meson-python,
  numpy,
  setuptools-scm,

  # dependencies
  formulaic,
  mypy-extensions,
  pandas,
  pyhdfe,
  scipy,
  statsmodels,

  # tests
  pytestCheckHook,
  xarray,
}:

buildPythonPackage (finalAttrs: {
  pname = "linearmodels";
  version = "7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bashtage";
    repo = "linearmodels";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j+W1AHiIX8qTvtGoms8UPBkcniarlTLNACksnlIc7b8=";
  };

  patches = [
    # Fix: Fit random effects with two zero variance components
    (fetchpatch {
      url = "https://github.com/bashtage/linearmodels/commit/7e16f18d4fbcde4fbeca82fd093525a116802fe4.patch";
      hash = "sha256-Dj0rRlZFeUOlQSAlNYJAruIS+GvHzT6G/4lXZ8TltrY=";
    })
  ];

  # tries to execute linearmodels/_build/git_version.py at build time
  # which would require keeping the .git tree
  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools_scm>=9.2.0,<10" "setuptools_scm"
  '';

  build-system = [
    cython
    meson-python
    numpy
    setuptools-scm
  ];

  dependencies = [
    formulaic
    mypy-extensions
    numpy
    pandas
    pyhdfe
    scipy
    statsmodels
  ];

  pythonImportsCheck = [ "linearmodels" ];

  nativeCheckInputs = [
    pytestCheckHook
    xarray
  ];

  preCheck = ''
    rm linearmodels/__init__.py
  '';

  disabledTestPaths = [
    # Skip long-running tests
    "linearmodels/tests/panel/test_panel_ols.py"

    # Duplicate parametrization IDs detected, but strict_parametrization_ids is set
    "linearmodels/tests/system"
    "linearmodels/tests/panel"
  ];

  meta = {
    description = "Models for panel data, system regression, instrumental variables and asset pricing";
    homepage = "https://bashtage.github.io/linearmodels/";
    changelog = "https://github.com/bashtage/linearmodels/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.ncsa;
    maintainers = with lib.maintainers; [ jherland ];
  };
})
