{
  lib,
  buildPythonPackage,
  fetchPypi,

  # dependencies
  bokeh,
  django,
  fastapi,
  holoviews,
  jupyterlab,
  libcst,
  linkify-it-py,
  markdown,
  markdown-it-py,
  matplotlib,
  mdit-py-plugins,
  mypy,
  narwhals,
  nh3,
  packaging,
  pandas,
  pandas-stubs,
  panel-material-ui,
  param,
  pillow,
  plotly,
  pyviz-comms,
  requests,
  tqdm,
  types-markdown,
  types-psutil,
  types-requests,
  types-tqdm,
  typing-extensions,
  uvicorn,
  watchfiles,

  withMaterialUi ? true,
}:

buildPythonPackage (finalAttrs: {
  pname = "panel";
  version = "1.11.2";
  format = "wheel";

  # We fetch a wheel because it contains ~75 pre-built javascript dependencies
  # pinned to specific versions (and included in their filenames).
  src = fetchPypi {
    inherit (finalAttrs) pname version;
    format = "wheel";
    hash = "sha256-cPhdh6mZJ76reoRJR0Ys4C2+ZBzA6vrO1o5Qbla0K/U=";
    dist = "py3";
    python = "py3";
  };

  pythonRelaxDeps = [ "bokeh" ];

  pythonRemoveDeps = lib.optionals (!withMaterialUi) [ "panel-material-ui" ];

  dependencies = [
    bokeh
    linkify-it-py
    markdown
    markdown-it-py
    mdit-py-plugins
    narwhals
    nh3
    packaging
    param
    pyviz-comms
    requests
    tqdm
    typing-extensions
  ]
  ++ lib.optionals withMaterialUi [ panel-material-ui ];

  optional-dependencies = {
    dev = [
      libcst
      watchfiles
    ];
    django = [
      django
      uvicorn
    ];
    fastapi = [
      fastapi
    ];
    migrate = [
      libcst
    ];
    mypy = [
      mypy
      pandas-stubs
      types-markdown
      types-psutil
      types-requests
      types-tqdm
      typing-extensions
    ];
    recommended = [
      holoviews
      jupyterlab
      matplotlib
      pandas
      pillow
      plotly
    ];
  };

  pythonImportsCheck = [ "panel" ];

  # No tests in wheel
  doCheck = false;

  meta = {
    description = "High level dashboarding library for python visualization libraries";
    mainProgram = "panel";
    homepage = "https://github.com/holoviz/panel";
    changelog = "https://github.com/holoviz/panel/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode # built python files
      fromSource # bundled javascript dependencies
    ];
    maintainers = with lib.maintainers; [
      locnide
      sarahec
    ];
  };
})
