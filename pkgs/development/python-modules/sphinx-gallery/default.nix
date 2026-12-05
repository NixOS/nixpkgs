{
  lib,
  pkgs,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  pillow,
  sphinx,

  # optional-dependencies
  absl-py,
  graphviz,
  intersphinx-registry,
  ipython,
  joblib,
  jupyterlite-sphinx,
  lxml,
  matplotlib,
  mypy,
  numpy,
  packaging,
  plotly,
  pydata-sphinx-theme,
  pytest,
  pytest-cov,
  pytest-xdist,
  seaborn,
  sphinx-design,
  sphinxcontrib-video,
  statsmodels,
  threadpoolctl,
  ty,
  types-docutils,
  types-pillow,
  memory-profiler,

  # tests
  ffmpeg,
  optipng,
  pypandoc,
  jupyterlite-app,
  python,
  writableTmpDirAsHomeHook,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "sphinx-gallery";
  version = "0.22.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sphinx-gallery";
    repo = "sphinx-gallery";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uZMKmbmfjf33mUEO/oC1Q61h/EiPQMm5x+6DxeFoX80=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    pillow
    sphinx
  ];

  optional-dependencies = {
    animations = [
      sphinxcontrib-video
    ];
    dev = [
      absl-py
      graphviz
      intersphinx-registry
      ipython
      joblib
      jupyterlite-sphinx
      lxml
      matplotlib
      numpy
      packaging
      plotly
      pydata-sphinx-theme
      pytest
      pytest-cov
      pytest-xdist
      seaborn
      sphinx-design
      sphinxcontrib-video
      statsmodels
      threadpoolctl
      ty
      types-docutils
      types-pillow
      #types-pygments
    ];
    jupyterlite = [
      jupyterlite-sphinx
    ];
    parallel = [
      joblib
    ];
    recommender = [
      numpy
      threadpoolctl
    ];
    show-api-usage = [
      graphviz
    ];
    show-memory = [
      memory-profiler
    ];
  };

  postPatch = ''
    substituteInPlace sphinx_gallery/tests/test_full.py --replace-fail \
      'thumbnail = np.asarray(Image.open(thumb_fname))' \
      'thumbnail = np.asarray(Image.open(thumb_fname).convert("RGB"))'
  '';

  nativeCheckInputs = [
    ffmpeg
    pkgs.graphviz
    optipng
    pypandoc
    pytestCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.dev
  ++ finalAttrs.passthru.optional-dependencies.show-api-usage;

  preCheck = ''
    unset SOURCE_DATE_EPOCH
    export JUPYTERLITE_APP_ARCHIVE="${jupyterlite-app}/share/jupyter/lite/jupyterlite-app-${jupyterlite-app.version}.tgz"

    # Generate offline Intersphinx objects.inv from installed packages
    mkdir -p "$TMPDIR/inv"
    cat > "$TMPDIR/inv/conf.py" << 'EOF'
    extensions = ["sphinx.ext.autodoc", "sphinx.ext.autosummary"]
    autosummary_generate = True
    autosummary_imported_members = True
    autodoc_default_options = {"members": True, "undoc-members": True}
    EOF
    python - << 'EOF' > "$TMPDIR/inv/index.rst"
    import importlib, pkgutil
    print(".. autosummary::\n   :toctree: gen\n")
    for top in ("numpy", "matplotlib", "joblib", "warnings", "itertools", "builtins"):
        mod = importlib.import_module(top)
        print(f"   {top}")
        for _, name, _ in pkgutil.walk_packages(getattr(mod, "__path__", []), f"{top}.", onerror=lambda _: None):
            if "._" not in name and ".tests" not in name:
                print(f"   {name}")
    EOF
    sphinx-build -Q -b html "$TMPDIR/inv" "$TMPDIR/inv/_build" || true

    substituteInPlace sphinx_gallery/tests/tinybuild/doc/conf.py \
      --replace-fail ", None)" ", \"$TMPDIR/inv/_build/objects.inv\")"
  '';

  # TODO:
  disabledTests = [
    # urllib.error.URLError: <urlopen error [Errno -3] Temporary failure in name resolution>
    "test_embed_code_links_get_data"
  ];

  pythonImportsCheck = [
    "sphinx_gallery"
  ];

  meta = {
    description = "Sphinx extension for automatic generation of an example gallery";
    homepage = "https://github.com/sphinx-gallery/sphinx-gallery";
    changelog = "https://github.com/sphinx-gallery/sphinx-gallery/blob/${finalAttrs.src.rev}/CHANGES.rst";
    mainProgram = "sphinx_gallery_py2jupyter";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
