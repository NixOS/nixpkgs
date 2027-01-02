{
  lib,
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
  memory-profiler,

  # tests
  ffmpeg,
  graphviz-nox,
  optipng,
  pypandoc,
  jupyterlite-app,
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
    # optipng converts low-color thumbnails (like broken_example.png) to palette mode ("P")
    substituteInPlace sphinx_gallery/tests/test_full.py --replace-fail \
      'thumbnail = np.asarray(Image.open(thumb_fname))' \
      'thumbnail = np.asarray(Image.open(thumb_fname).convert("RGBA"))'
  '';

  nativeCheckInputs = [
    ffmpeg
    graphviz-nox
    optipng
    pypandoc
    pytestCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.dev;

  preCheck = ''
    # Otherwise write_computation_times defaults to false and test_timings/test_rebuild fail
    unset SOURCE_DATE_EPOCH
    export JUPYTERLITE_APP_ARCHIVE="${jupyterlite-app}/share/jupyter/lite/jupyterlite-app-${jupyterlite-app.version}.tgz"

    # Provide a minimal offline Intersphinx inventory for tinybuild tests
    python - << 'EOF'
    import os, zlib
    from pathlib import Path
    entries = """
    list py:class 1 library/stdtypes.html#$ -
    warnings.warn py:function 1 library/warnings.html#$ -
    itertools.compress py:function 1 library/itertools.html#$ -
    pathlib.Path py:class 1 library/pathlib.html#$ -
    pathlib.PurePosixPath py:class 1 library/pathlib.html#$ -
    os.PathLike py:class 1 library/os.html#$ -
    ast.Module py:class 1 library/ast.html#$ -
    sorted py:function 1 library/functions.html#$ -
    generator std:term 1 glossary.html#term-generator -
    numpy py:module 1 reference/index.html#module-$ -
    numpy.arange py:function 1 reference/generated/numpy.arange.html#$ -
    numpy.ndarray py:class 1 reference/generated/numpy.ndarray.html#$ -
    numpy.sin py:data 1 reference/generated/numpy.sin.html#$ -
    numpy.linspace py:function 1 reference/generated/numpy.linspace.html#$ -
    numpy.random.RandomState py:class 1 reference/random/legacy.html#$ -
    matplotlib.colors py:module 1 api/colors_api.html#module-$ -
    matplotlib.colors.is_color_like py:function 1 api/_as_gen/matplotlib.colors.is_color_like.html#$ -
    matplotlib.pyplot py:module 1 api/pyplot_summary.html#module-$ -
    matplotlib.pyplot.plot py:function 1 api/_as_gen/matplotlib.pyplot.plot.html#$ -
    matplotlib.pyplot.figure py:function 1 api/_as_gen/matplotlib.pyplot.figure.html#$ -
    matplotlib.figure.Figure py:class 1 api/_as_gen/matplotlib.figure.Figure.html#$ -
    matplotlib.figure.Figure.tight_layout py:method 1 api/_as_gen/matplotlib.figure.Figure.tight_layout.html#$ -
    matplotlib.figure.Figure.savefig py:method 1 api/_as_gen/matplotlib.figure.Figure.savefig.html#$ -
    matplotlib.axes.Axes.plot py:method 1 api/_as_gen/matplotlib.axes.Axes.plot.html#$ -
    matplotlib.RcParams py:class 1 api/matplotlib_configuration_api.html#$ -
    mpl_toolkits.mplot3d.axes3d.Axes3D.plot py:method 1 api/_as_gen/mpl_toolkits.mplot3d.axes3d.Axes3D.plot.html#$ -
    joblib.Parallel py:class 1 generated/joblib.Parallel.html#$ -
    """.strip()
    header = b"# Sphinx inventory version 2\n# Project: x\n# Version: 1\n# The remainder of this file is compressed using zlib.\n"
    Path(os.environ["TMPDIR"], "objects.inv").write_bytes(header + zlib.compress(entries.encode()))
    EOF

    substituteInPlace sphinx_gallery/tests/tinybuild/doc/conf.py \
      --replace-fail ", None)" ", \"$TMPDIR/objects.inv\")"
  '';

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
