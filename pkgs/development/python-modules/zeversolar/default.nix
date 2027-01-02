{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  pytest-mock,
  pytestCheckHook,
  requests,
  retry2,
}:

buildPythonPackage (finalAttrs: {
  pname = "zeversolar";
  version = "0.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kvanzuijlen";
    repo = "zeversolar";
    tag = finalAttrs.version;
    hash = "sha256-6bJ/CeL922QPZihKFtmYYN3Bq4L2w7BG2BOjFxQcE4A=";
  };

  build-system = [ poetry-core ];

  dependencies = [
    requests
    retry2
  ];

  nativeCheckInputs = [
    pytest-mock
    pytestCheckHook
  ];

  pythonImportsCheck = [ "zeversolar" ];

  meta = {
    description = "Module to interact with the local CGI provided by ZeverSolar";
    homepage = "https://github.com/kvanzuijlen/zeversolar";
    changelog = "https://github.com/kvanzuijlen/zeversolar/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
