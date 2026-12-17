{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  gitUpdater,
  flit-core,
  pytest,
}:

buildPythonPackage rec {
  pname = "pytest-unmagic";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dimagi";
    repo = "pytest-unmagic";
    tag = "v${version}";
    hash = "sha256-M7eTZmLkSm1XGgF3ijzenkXcy8zBawauM9+AUxA9RDg=";
  };

  # Adjust for newer dependencies.
  # Remove when https://github.com/dimagi/pytest-unmagic/pull/11 is merged.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "flit_core >=3.2,<4" "flit_core"
    substituteInPlace tests/test_fixtures.py \
      --replace-fail 'test_fixture_uses_fixture.py:9' 'test_fixture_uses_fixture.py:8' \
      --replace-fail 'test_basic.py:4' 'test_basic.py:3'
  '';

  build-system = [
    flit-core
  ];

  dependencies = [ pytest ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "unmagic" ];

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    description = "Pytest fixtures with conventional import semantics";
    homepage = "https://github.com/dimagi/pytest-unmagic";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
}
