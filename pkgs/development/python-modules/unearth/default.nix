{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  packaging,
  pdm-backend,
  httpx2,
  flask,
  pytest-httpserver,
  pytest-mock,
  pytestCheckHook,
  requests-wsgi-adapter,
  trustme,
}:

buildPythonPackage rec {
  pname = "unearth";
  version = "0.19.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "frostming";
    repo = "unearth";
    tag = version;
    hash = "sha256-tbHtYM67LcDkk693e14ylPU2Zj+BR8bYtmKDCGHpkCE=";
  };

  build-system = [ pdm-backend ];

  dependencies = [
    packaging
    httpx2
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    flask
    pytest-httpserver
    pytest-mock
    pytestCheckHook
    requests-wsgi-adapter
    trustme
  ];

  pythonImportsCheck = [ "unearth" ];

  meta = {
    description = "Utility to fetch and download Python packages";
    homepage = "https://github.com/frostming/unearth";
    changelog = "https://github.com/frostming/unearth/releases/tag/${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ betaboon ];
    mainProgram = "unearth";
  };
}
