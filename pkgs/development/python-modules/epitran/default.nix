{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  jamo,
  marisa-trie,
  panphon,
  regex,
  requests,

  # tests
  pytest-xdist,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "epitran";
  version = "1.36.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dmort27";
    repo = "epitran";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jL6jL/tDvNiakyQaiFSSUacLMbRKEHGEaR1Sw2gzyyo=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    jamo
    marisa-trie
    panphon
    regex
    requests
  ];

  nativeCheckInputs = [
    pytest-xdist
    pytestCheckHook
  ];

  disabledTestPaths = [
    # Requires network access to download CC-Canto.
    "epitran/test/test_yue.py::TestYue2"
  ];

  pythonImportsCheck = [
    "epitran"
    "epitran.backoff"
    "epitran.vector"
  ];

  meta = {
    description = "Tools for transcribing languages into IPA";
    homepage = "https://github.com/dmort27/epitran";
    changelog = "https://github.com/dmort27/epitran/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ vizid ];
  };
})
