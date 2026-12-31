{
  lib,
  aiomqtt,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  requests,
}:

buildPythonPackage (finalAttrs: {
  pname = "justnimbus";
  version = "0.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kvanzuijlen";
    repo = "justnimbus";
    tag = finalAttrs.version;
    hash = "sha256-mCoHX3m5fNlsSzARHh5AI5m9h1t7HUjkOpdMVQ/hh7g=";
  };

  build-system = [ poetry-core ];

  dependencies = [
    aiomqtt
    requests
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "justnimbus" ];

  meta = {
    description = "Library for the JustNimbus API";
    homepage = "https://github.com/kvanzuijlen/justnimbus";
    changelog = "https://github.com/kvanzuijlen/justnimbus/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
