{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  guidata,
  imagecodecs,
  makefun,
  numpy,
  packaging,
  pandas,
  pywavelets,
  scikit-image,
  scipy,

  # optional-dependencies
  babel,
  build,
  coverage,
  jsonschema,
  pre-commit,
  pylint,
  ruff,
  wheel,
  matplotlib,
  myst-nb,
  myst-parser,
  opencv-python-headless,
  plotpy,
  pydata-sphinx-theme,
  pyqt5,
  qtpy,
  sphinx,
  sphinx-copybutton,
  sphinx-design,
  sphinx-gallery,
  sphinx-intl,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "sigima";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.4.1";
=======
<<<<<<< HEAD
  version = "1.4.1";
=======
  version = "1.4.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.2";
=======
  version = "1.4.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "DataLab-Platform";
    repo = "Sigima";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-hrkGBSWtKuLXVHi0RXyUWf66XkhLPgdOHaUTrNtBrVU=";
=======
<<<<<<< HEAD
    hash = "sha256-hrkGBSWtKuLXVHi0RXyUWf66XkhLPgdOHaUTrNtBrVU=";
=======
    hash = "sha256-NuU704oGCZY8smXA2mzlsFg1VaWdyZrGaxGnFy1t1SM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-NuU704oGCZY8smXA2mzlsFg1VaWdyZrGaxGnFy1t1SM=";
=======
    hash = "sha256-hrkGBSWtKuLXVHi0RXyUWf66XkhLPgdOHaUTrNtBrVU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    guidata
    imagecodecs
    makefun
    numpy
    packaging
    pandas
    pywavelets
    scikit-image
    scipy
  ];

  optional-dependencies = {
    dev = [
      babel
      build
      coverage
      pre-commit
      pylint
      ruff
      setuptools
      wheel
    ];
    doc = [
      matplotlib
      myst-nb
      myst-parser
      opencv-python-headless
      plotpy
      pydata-sphinx-theme
      pyqt5
      qtpy
      sphinx
      sphinx-copybutton
      sphinx-design
      sphinx-gallery
      sphinx-intl
    ];
    opencv = [
      opencv-python-headless
    ];
    qt = [
      plotpy
      pyqt5
      qtpy
    ];
  };

  disabledTests = [
    # TODO re-enable this test when imagecodecs with cctitt support
    # added in https://github.com/NixOS/nixpkgs/pull/582105 is available for nixpkgs master
    "test_read_ccitt_group4_tiff"
  ];

  nativeCheckInputs = [
    pytestCheckHook
    jsonschema
  ];

  pythonImportsCheck = [
    "sigima"
  ];

  meta = {
    description = "Scientific computing engine for 1D signals and 2D images";
    homepage = "https://github.com/DataLab-Platform/Sigima";
    changelog = "https://github.com/DataLab-Platform/Sigima/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
