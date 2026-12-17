{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "btsocket";
  version = "0.3.1";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "ukBaz";
    repo = "python-btsocket";
    tag = "v${version}";
    hash = "sha256-3SZxpOOKuNoQBtDUXVjpnSugLuZLLtGVc8djH2ktjvI=";
  };

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "btsocket" ];

  meta = {
    description = "Library to interact with the Bluez Bluetooth Management API";
    homepage = "https://github.com/ukBaz/python-btsocket";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
