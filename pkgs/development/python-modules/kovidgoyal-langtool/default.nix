{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
  pytest-xdist,
  lxml,
  regex,
}:
buildPythonPackage rec {
  pname = "kovidgoyal-langtool";
  version = "1.3.0";
  pyproject = true;

  # with https://github.com/kovidgoyal/langtool/commit/bc951d622e23caf6bb351443dd21fbe496cb95e9 it should be possible to use fetchPypi
  src = fetchFromGitHub {
    owner = "kovidgoyal";
    repo = "langtool";
    tag = "v${version}";
    hash = "sha256-wtPn0zhXjzNCFkvzztJhyX2Ymhuef+N04aeFrSEM5t0=";
  };

  build-system = [ setuptools ];

  dependencies = [
    lxml
    regex
  ];

  disabledTests = [
    "test_jlanguagetool" # uses network
    "test_diskcache" # uses network
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
  ];

  pythonImportsCheck = [ "langtool" ];

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail \
        "env=dict(os.environ, PYTHONHASHSEED='0'))" \
        "env=dict(os.environ, PYTHONHASHSEED='0'), check=True)"

    # workaround for rule table test
    substituteInPlace setup.py \
      --replace-fail \
        "jobs = os.environ.get('LANGTOOL_RULE_TABLES_JOBS')" \
        "cmd += ['--languages', 'en']; jobs = os.environ.get('LANGTOOL_RULE_TABLES_JOBS')"
  '';

  env = {
    HOME = "/tmp";
  };

  meta = {
    homepage = "https://pypi.org/project/kovidgoyal-langtool";
    changelog = "https://github.com/kovidgoyal/langtool/releases/tag/v${version}";
    description = "Grammar and style checking based on LanguageTool rules, ported to Python with a C extension";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ ar4m1s ];
  };
}
