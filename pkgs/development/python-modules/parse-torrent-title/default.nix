{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "parse-torrent-title";
  version = "2.8.2";
  pyproject = true;

  src = fetchPypi {
    pname = "parse_torrent_title";
    inherit version;
    hash = "sha256-/DXI6Ekb9dzppGZxMAMBOyo6J2dHkvxk46Q+t8Sy2AU=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [ pytestCheckHook ];

  # Test data generator
  disabledTestPaths = [ "tests/test_generator.py" ];

  pythonImportsCheck = [ "PTN" ];

  meta = {
    description = "Extract media information from torrent-like filename";
    homepage = "https://github.com/platelminto/parse-torrent-title";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
