{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchMavenArtifact,

  setuptools,
  writableTmpDirAsHomeHook,
  languagetool,
  unzip,
  lxml,
  regex,
  pytestCheckHook,
  pytest-xdist,
}:

let
  catalan-pos-dict = fetchMavenArtifact {
    groupId = "org.softcatala";
    artifactId = "catalan-pos-dict";
    version = "3.3";
    hash = "sha256-5fMqrdGFLo5EKBBhHYmQbAY2mpTSpiwaFC6z6PW9ovE=";
  };
in

buildPythonPackage (finalAttrs: {
  pname = "kovidgoyal-langtool";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kovidgoyal";
    repo = "langtool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wtPn0zhXjzNCFkvzztJhyX2Ymhuef+N04aeFrSEM5t0=";
  };

  # Causes it to actually fail if it doesn't build the static rule tables, which are
  # required for calibre, and speeds things up by 2x apparently
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail \
        "env=dict(os.environ, PYTHONHASHSEED='0'))" \
        "env=dict(os.environ, PYTHONHASHSEED='0'), check=True)"
  '';

  # Get catalan and german extra dictionary files needed to build static rule tables
  preBuild = ''
    mkdir -p $HOME/.cache/langtool/dictionaries-v1/jars
    cp -r ${languagetool}/share/org/languagetool/resource/* $HOME/.cache/langtool/dictionaries-v1/
    chmod -R +w $HOME/.cache/langtool/dictionaries-v1/ca
    unzip -n ${catalan-pos-dict.jar} -d $TMP/catalan-pos-dict
    cp -r $TMP/catalan-pos-dict/org/languagetool/resource/* $HOME/.cache/langtool/dictionaries-v1/
  '';

  build-system = [ setuptools ];
  nativeBuildInputs = [
    writableTmpDirAsHomeHook
    languagetool
    unzip
  ];

  dependencies = [
    lxml
    regex
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
  ];

  disabledTests = [
    # Both of these tests look for extra files in the cache. We gather a minimum set of files
    # needed for compilation in the cache, but not an entire cache to allow testing of all languages
    "test_same_results_with_and_without_cache"
    "test_java_rules"
  ];

  meta = {
    homepage = "https://pypi.org/project/kovidgoyal-langtool";
    changelog = "https://github.com/kovidgoyal/langtool/releases/tag/v${finalAttrs.version}";
    description = "Grammar and style checking based on LanguageTool rules, ported to Python with a C extension";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [
      sempiternal-aurora
      ar4m1s
    ];
  };
})
