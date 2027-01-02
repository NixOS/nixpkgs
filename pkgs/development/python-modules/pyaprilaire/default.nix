{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytest9_1CheckHook,
  crc,
  setuptools,
  pythonOlder,
  pytest-asyncio_0,
}:

buildPythonPackage rec {
  pname = "pyaprilaire";
  version = "0.10.0";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "chamberlain2007";
    repo = "pyaprilaire";
    tag = version;
    hash = "sha256-jh2P8LVmXDYVzQ15meC6OQIXa0D2RrsKL7+Pt5up2ro=";
  };

  build-system = [ setuptools ];

  dependencies = [ crc ];

  pythonImportsCheck = [ "pyaprilaire" ];

  nativeCheckInputs = [
    pytest9_1CheckHook
    pytest-asyncio_0
  ];

  meta = {
    changelog = "https://github.com/chamberlain2007/pyaprilaire/releases/tag/${src.tag}";
    description = "Python library for interacting with Aprilaire thermostats";
    homepage = "https://github.com/chamberlain2007/pyaprilaire";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
