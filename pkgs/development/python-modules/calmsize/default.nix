{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage rec {
  pname = "calmsize";
  version = "0.1.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Stonesjtu";
    repo = "calmsize";
    tag = version;
    hash = "sha256-Vqopu6Ogc+YFDG6UoaEJ7M5DJWq9ZyGvOnURv7XJCEY=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "calmsize" ];

  meta = {
    description = "Take a number of bytes and return a human-readable string";
    homepage = "https://github.com/Stonesjtu/calmsize";
    changelog = "https://github.com/Stonesjtu/calmsize/blob/${version}/CHANGES.md";
    license = lib.licenses.zpl21;
    maintainers = with lib.maintainers; [ jherland ];
  };
}
