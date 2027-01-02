{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flask,
  karton-core,
  mistune,
  networkx,
  packaging,
  prometheus-client,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "karton-dashboard";
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "CERT-Polska";
    repo = "karton-dashboard";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DYfL//i1gJ0ci7jVPtrMKC8j+i5/L8rvmbs8zz6Eq2M=";
  };

  pythonRelaxDeps = [
    "Flask"
    "karton-core"
    "mistune"
    "networkx"
    "prometheus_client"
  ];

  build-system = [ setuptools ];

  dependencies = [
    flask
    karton-core
    mistune
    networkx
    packaging
    prometheus-client
  ];

  # Project has no tests. pythonImportsCheck requires MinIO configuration
  doCheck = false;

  meta = {
    description = "Web application that allows for Karton task and queue introspection";
    homepage = "https://github.com/CERT-Polska/karton-dashboard";
    changelog = "https://github.com/CERT-Polska/karton-dashboard/releases/tag/v${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "karton-dashboard";
  };
})
