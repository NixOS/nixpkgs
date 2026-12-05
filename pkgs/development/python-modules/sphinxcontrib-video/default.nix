{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  wheel,
  sphinx,
  mypy,
  nox,
  pre-commit,
  pydata-sphinx-theme,
  sphinx-design,
  beautifulsoup4,
  defusedxml,
  pytest,
  pytest-cov,
  pytest-regressions,
}:

buildPythonPackage (finalAttrs: {
  pname = "sphinxcontrib-video";
  version = "0.4.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sphinx-contrib";
    repo = "video";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h/k9P9fVcVVwO/6rPSGsspRhbn3eTHP7HkzjghJXVHU=";
  };

  build-system = [
    setuptools
    wheel
  ];

  dependencies = [
    sphinx
  ];

  optional-dependencies = {
    dev = [
      mypy
      nox
      pre-commit
    ];
    doc = [
      pydata-sphinx-theme
      sphinx-design
    ];
  };

  nativeCheckInputs = [
    beautifulsoup4
    defusedxml
    pytest
    pytest-cov
    pytest-regressions
  ];

  pythonImportsCheck = [
    "sphinxcontrib.video"
  ];

  meta = {
    description = "A sphinx plugin that enables embedding of HTML5 videos";
    homepage = "https://github.com/sphinx-contrib/video";
    changelog = "https://github.com/sphinx-contrib/video/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.teams; [ ngi ];
  };
})
