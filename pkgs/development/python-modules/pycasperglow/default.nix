{
  lib,
  bleak,
  bleak-retry-connector,
  buildPythonPackage,
  fetchFromGitHub,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
  setuptools-scm,
}:

buildPythonPackage (finalAttrs: {
  pname = "pycasperglow";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mikeodr";
    repo = "pycasperglow";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/P9dBdC6WCrjqIkucMynJJQz9kwOpe/On7TOdgmusss=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    bleak
    bleak-retry-connector
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pycasperglow" ];

  meta = {
    description = "Async Python library for controlling Casper Glow lights via BLE";
    homepage = "https://github.com/mikeodr/pycasperglow";
    changelog = "https://github.com/mikeodr/pycasperglow/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
