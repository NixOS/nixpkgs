{
  lib,
  aiofiles,
  buildPythonPackage,
  fetchFromGitHub,
  orjson,
  pdm-backend,
  pytest-asyncio,
  pytestCheckHook,
  pythonOlder,
}:

buildPythonPackage rec {
  pname = "aiopathlib";
  version = "0.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "waketzheng";
    repo = "aiopathlib";
    tag = "v${version}";
    hash = "sha256-L4kvdENJxO8mdj6WQ2k7sdNp7kD/soCMQuWb/jNibHs=";
  };

  build-system = [ pdm-backend ];

  dependencies = [ aiofiles ];

  optional-dependencies = {
    accel = [ orjson ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTests = [
    # Requires /dev to be a mount point containing block devices.
    "test_stat_lstat_is_sth"
  ];

  pythonImportsCheck = [ "aiopathlib" ];

  meta = {
    description = "Pathlib support for asyncio";
    homepage = "https://github.com/waketzheng/aiopathlib";
    changelog = "https://github.com/waketzheng/aiopathlib/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
