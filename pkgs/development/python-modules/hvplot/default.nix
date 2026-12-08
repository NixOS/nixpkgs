{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  packaging,
  panel,
  param,
  bokeh,
  colorcet,
  holoviews,
  pandas,
  numpy,

  # tests
  bokeh-sampledata,
  dask,
  matplotlib,
  parameterized,
  plotly,
  pyarrow,
  pytest-randomly,
  pytest-socket,
  pytest-xdist,
  pytestCheckHook,
  scipy,
  selenium,
  xarray,
}:

buildPythonPackage (finalAttrs: {
  pname = "hvplot";
  version = "0.13.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "holoviz";
    repo = "hvplot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JPGkSVQBXnzGeCqVmwad2M1qYoSLaLZOwX3fk0ZI/4A=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    bokeh
    colorcet
    holoviews
    numpy
    packaging
    pandas
    panel
    param
  ];

  nativeCheckInputs = [
    bokeh-sampledata
    dask
    matplotlib
    parameterized
    plotly
    pyarrow
    pytest-randomly
    pytest-socket
    pytest-xdist
    pytestCheckHook
    scipy
    selenium
    xarray
  ];

  disabledTests = [
    # Legacy dask-expr implementation is deprecated
    # NotImplementedError: The legacy implementation is no longer supported
    "test_dask_dataframe_patched"
    "test_dask_series_patched"
  ];

  disabledTestPaths = [
    # Legacy dask-expr implementation is deprecated
    # NotImplementedError: The legacy implementation is no longer supported
    "hvplot/tests/plotting/testcore.py"
    "hvplot/tests/testcharts.py"
    "hvplot/tests/testgeowithoutgv.py"

    # All of the following below require xarray.tutorial files that require
    # downloading files from the internet (not possible in the sandbox).
    "hvplot/tests/testgeo.py"
    "hvplot/tests/testinteractive.py"
    "hvplot/tests/testui.py"
    "hvplot/tests/testutil.py"
  ];

  # need to set MPLBACKEND=agg for headless matplotlib for darwin
  # https://github.com/matplotlib/matplotlib/issues/26292
  preCheck = ''
    export MPLBACKEND=agg
  '';

  pythonImportsCheck = [ "hvplot.pandas" ];

  meta = {
    description = "High-level plotting API for the PyData ecosystem built on HoloViews";
    homepage = "https://hvplot.pyviz.org";
    changelog = "https://github.com/holoviz/hvplot/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ locnide ];
  };
})
