{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flaky,
  hatch-vcs,
  hatchling,
  httpx2,
  pytest-random-order,
  pytest-recording,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "pylast";
  version = "7.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pylast";
    repo = "pylast";
    tag = version;
    hash = "sha256-ohs5aSm+sssBN6ubnkiP5kBm/oU/ZSdFImUYgy9mX7s=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [ httpx2 ];

  nativeCheckInputs = [
    flaky
    pytest-random-order
    pytest-recording
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pylast" ];

  meta = {
    description = "Python interface to last.fm (and compatibles)";
    homepage = "https://github.com/pylast/pylast";
    changelog = "https://github.com/pylast/pylast/releases/tag/${src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      fab
      rvolosatovs
    ];
  };
}
