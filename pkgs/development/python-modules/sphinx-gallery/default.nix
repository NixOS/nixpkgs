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
    pkgs.graphviz # TODO how to avoid `pkgs`
    optipng
    pypandoc
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.dev
  ++ finalAttrs.passthru.optional-dependencies.show-api-usage;

  preCheck = ''
    unset SOURCE_DATE_EPOCH
    export JUPYTERLITE_APP_ARCHIVE="${jupyterlite-app}/share/jupyter/lite/jupyterlite-app-${jupyterlite-app.version}.tgz"

    python - << 'EOF'
    import zlib
    from pathlib import Path

    def make_inv(path, project, entries):
        header = f"# Sphinx inventory version 2\n# Project: {project}\n# Version: 1.0\n# The remainder of this file is compressed using zlib.\n".encode()
        body = "\n".join(f"{name} {role} 1 {uri} -" for name, role, uri in entries).encode()
        Path(path).write_bytes(header + zlib.compress(body))

    inv_dir = Path("sphinx_gallery/tests/tinybuild/doc/_inv")
    inv_dir.mkdir(exist_ok=True)
    make_inv(inv_dir / "python.inv", "Python", [
        ("list", "py:class", "library/stdtypes.html#list"),
        ("warnings.warn", "py:function", "library/warnings.html#warnings.warn"),
        ("itertools.compress", "py:function", "library/itertools.html#itertools.compress"),
        ("pathlib.Path", "py:class", "library/pathlib.html#pathlib.Path"),
        ("pathlib.PurePosixPath", "py:class", "library/pathlib.html#pathlib.PurePosixPath"),
        ("os.PathLike", "py:class", "library/os.html#os.PathLike"),
        ("ast.Module", "py:class", "library/ast.html#ast.Module"),
        ("sorted", "py:func", "library/functions.html#sorted"),
        ("generator", "std:term", "glossary.html#term-generator"),
    ])
    make_inv(inv_dir / "numpy.inv", "NumPy", [
        ("numpy", "py:module", "reference/index.html#module-numpy"),
        ("numpy.arange", "py:function", "reference/generated/numpy.arange.html#numpy.arange"),
        ("numpy.ndarray", "py:class", "reference/generated/numpy.ndarray.html#numpy.ndarray"),
        ("numpy.sin", "py:data", "reference/generated/numpy.sin.html#numpy.sin"),
        ("numpy.linspace", "py:function", "reference/generated/numpy.linspace.html#numpy.linspace"),
        ("numpy.random.RandomState", "py:class", "reference/random/legacy.html#numpy.random.RandomState"),
    ])
    make_inv(inv_dir / "matplotlib.inv", "Matplotlib", [
        ("matplotlib.colors", "py:module", "api/colors_api.html#module-matplotlib.colors"),
        ("matplotlib.colors.is_color_like", "py:function", "api/_as_gen/matplotlib.colors.is_color_like.html#matplotlib.colors.is_color_like"),
        ("matplotlib.pyplot", "py:module", "api/pyplot_summary.html#module-matplotlib.pyplot"),
        ("matplotlib.pyplot.plot", "py:function", "api/_as_gen/matplotlib.pyplot.plot.html#matplotlib.pyplot.plot"),
        ("matplotlib.pyplot.figure", "py:function", "api/_as_gen/matplotlib.pyplot.figure.html#matplotlib.pyplot.figure"),
        ("matplotlib.figure.Figure.tight_layout", "py:method", "api/_as_gen/matplotlib.figure.Figure.tight_layout.html#matplotlib.figure.Figure.tight_layout"),
        ("matplotlib.figure.Figure.savefig", "py:method", "api/_as_gen/matplotlib.figure.Figure.savefig.html#matplotlib.figure.Figure.savefig"),
        ("matplotlib.axes.Axes.plot", "py:method", "api/_as_gen/matplotlib.axes.Axes.plot.html#matplotlib.axes.Axes.plot"),
        ("matplotlib.figure.Figure", "py:class", "api/_as_gen/matplotlib.figure.Figure.html#matplotlib.figure.Figure"),
        ("matplotlib.RcParams", "py:class", "api/matplotlib_configuration_api.html#matplotlib.RcParams"),
        ("mpl_toolkits.mplot3d.axes3d.Axes3D.plot", "py:method", "api/_as_gen/mpl_toolkits.mplot3d.axes3d.Axes3D.plot.html#mpl_toolkits.mplot3d.axes3d.Axes3D.plot"),
    ])
    make_inv(inv_dir / "joblib.inv", "joblib", [
        ("joblib.Parallel", "py:class", "generated/joblib.Parallel.html#joblib.Parallel"),
    ])
    EOF

    cat >> sphinx_gallery/tests/tinybuild/doc/conf.py << 'EOF'
    intersphinx_mapping = {
        "python": ("https://python.org", "_inv/python.inv"),
        "numpy": ("https://numpy.org", "_inv/numpy.inv"),
        "matplotlib": ("https://matplotlib.org", "_inv/matplotlib.inv"),
        "joblib": ("https://readthedocs.io", "_inv/joblib.inv"),
    }
    EOF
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
