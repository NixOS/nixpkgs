{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  dill,
  jre_minimal,
  joblib,
  pandas,
  scikit-learn,

  # tests
  lxml,
  polars,
  pytestCheckHook,
  statsmodels,
}:

let
  jre = jre_minimal.override {
    modules = [
      "java.base"
      "java.desktop"
      "java.instrument"
      "java.logging"
      "java.net.http"
      "java.sql"
      "java.xml"
    ];
  };
in
buildPythonPackage (finalAttrs: {
  pname = "sklearn2pmml";
  version = "0.134.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jpmml";
    repo = "sklearn2pmml";
    tag = finalAttrs.version;
    hash = "sha256-yCBeSdId1pZ9zXibWoOpij/C7hveLXUPdd8z02evIsM=";
  };

  postPatch = ''
    substituteInPlace sklearn2pmml/__init__.py \
      --replace-fail 'result.extend(["java"])' 'result.extend(["${lib.getExe jre}"])'

    # Fix deprecated dash-separated key in setup.cfg
    substituteInPlace setup.cfg \
      --replace-fail "description-file" "description_file"
  '';

  build-system = [ setuptools ];

  dependencies = [
    dill
    joblib
    pandas
    scikit-learn
  ];

  nativeCheckInputs = [
    lxml
    polars
    pytestCheckHook
    statsmodels
  ];

  disabledTestPaths = [
    # Requires sklearn-pandas, which is unmaintained
    # (no release in ~5 years) and not available in nixpkgs.
    # Also requires sklego, which is not available in nixpkgs.
    "sklearn2pmml/decoration/tests/test_decoration.py"
    # Requires sklearn-pandas, which is unmaintained and not available in nixpkgs
    "sklearn2pmml/preprocessing/tests/test_preprocessing.py"
    # Requires sklearn-pandas, which is unmaintained and not available in nixpkgs
    "sklearn2pmml/tests/test_sklearn2pmml.py"
  ];

  disabledTests = [
    # Requires pcre2-py, which is broken in nixpkgs
    # (depends on broken haskellPackages.memfd)
    "PCRE2EngineTest"
  ];

  pythonImportsCheck = [ "sklearn2pmml" ];

  meta = {
    description = "Python library for converting Scikit-Learn pipelines to PMML";
    homepage = "https://github.com/jpmml/sklearn2pmml";
    changelog = "https://github.com/jpmml/sklearn2pmml/blob/${finalAttrs.version}/NEWS.md";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # bundled JAR files
    ];
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ b-rodrigues ];
  };
})
