{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  comet-ml,
  ipython,
  matplotlib,
  numpy,
  requests,
  scipy,
  selenium,
  urllib3,
  zipfile2,
  tqdm,
  reportlab,
  streamlit,
  boto3,
  plotly,
}:

buildPythonPackage (finalAttrs: {
  pname = "cometx";
  version = "3.6.15";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "comet-ml";
    repo = "cometx";
    tag = finalAttrs.version;
    hash = "sha256-NG3lVpAAydxnm2COeQ6e6zZxb/5EDqm9qy3G/dLpuC0=";
  };

  build-system = [ setuptools ];

  dependencies = [
    comet-ml
    ipython
    matplotlib
    numpy
    requests
    scipy
    selenium
    urllib3
    zipfile2
    tqdm
    reportlab
    streamlit
    boto3
    plotly
  ];

  # WARNING: Running the tests will create experiments, models, assets, etc.
  # on your Comet account.
  doCheck = false;

  pythonImportsCheck = [ "cometx" ];

  meta = {
    description = "Open source extensions for the Comet SDK";
    homepage = "https://github.com/comet-ml/comet-sdk-extensions/";
    changelog = "https://github.com/comet-ml/cometx/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jherland ];
    mainProgram = "cometx";
  };
})
