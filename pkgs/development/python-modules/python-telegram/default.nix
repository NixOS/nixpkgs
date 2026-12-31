{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  hatchling,
  tdlib,
  telegram-text,
}:

buildPythonPackage rec {
  pname = "python-telegram";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "alexander-akhmetov";
    repo = "python-telegram";
    tag = version;
    hash = "sha256-bufPl4gf8AGkIrJV+AsHLX7wTbq4+1akFok+OVvvYA4=";
  };

  postPatch = ''
    substituteInPlace telegram/tdjson.py \
      --replace-fail "ctypes.util.find_library(\"tdjson\")" \
                "\"${tdlib}/lib/libtdjson${stdenv.hostPlatform.extensions.sharedLibrary}\""
  '';

  build-system = [ hatchling ];

  dependencies = [ telegram-text ];

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [ "TestResolveTdjsonLibrary" ];

  pythonImportsCheck = [ "telegram.client" ];

  meta = {
    description = "Python client for the Telegram's tdlib";
    homepage = "https://github.com/alexander-akhmetov/python-telegram";
    changelog = "https://github.com/alexander-akhmetov/python-telegram/releases/tag/${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sikmir ];
  };
}
