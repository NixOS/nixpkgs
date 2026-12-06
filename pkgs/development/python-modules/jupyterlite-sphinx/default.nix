{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  docutils,
  jupyter-server,
  jupyterlab-server,
  jupyterlite-core,
  jupytext,
  nbformat,
  sphinx,

  # optional-dependencies
  hatch,
  myst-parser,
  pydata-sphinx-theme,
}:

buildPythonPackage (finalAttrs: {
  pname = "jupyterlite-sphinx";
  version = "0.23.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jupyterlite";
    repo = "jupyterlite-sphinx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cMMPf0CE0YMly6nHze2BZQLdNk32bS9tzVFYLAb38Ew=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    docutils
    jupyter-server
    jupyterlab-server
    jupyterlite-core
    finalAttrs.passthru.deps.jupytext
    nbformat
    sphinx
  ];

  optional-dependencies = {
    dev = [
      hatch
    ];
    docs = [
      #jupyterlite-xeus # missing, but not important
      myst-parser
      pydata-sphinx-theme
    ];
  };

  pythonRelaxDeps = [
    "jupyterlite-core"
  ];

  postPatch = ''
    # Fix UnboundLocalError when subprocess.run(..., check=True) fails with jupyterlite_silence=True
    substituteInPlace jupyterlite_sphinx/jupyterlite_sphinx.py \
      --replace-fail "except subprocess.CalledProcessError:" "except subprocess.CalledProcessError as e:" \
      --replace-fail "completed_process.stdout" "e.stdout" \
      --replace-fail "completed_process.stderr" "e.stderr"
  '';

  # upstream has no tests
  doCheck = false;

  pythonImportsCheck = [
    "jupyterlite_sphinx"
  ];

  passthru.deps.jupytext = jupytext.overridePythonAttrs (oldAttrs: {
    # FIX: lots of flaky tests
    doCheck = false;
  });

  meta = {
    description = "Sphinx extension that integrates JupyterLite within your Sphinx documentation";
    homepage = "https://github.com/jupyterlite/jupyterlite-sphinx";
    changelog = "https://github.com/jupyterlite/jupyterlite-sphinx/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
