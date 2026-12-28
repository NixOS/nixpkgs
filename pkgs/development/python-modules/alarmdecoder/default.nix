{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  mock,
  pyftdi,
  pyopenssl,
  pyserial,
  pytestCheckHook,
  pyusb,
  setuptools-scm,
}:

buildPythonPackage (finalAttrs: {
  pname = "alarmdecoder";
  version = "1.14.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nutechsoftware";
    repo = "alarmdecoder";
    tag = finalAttrs.version;
    hash = "sha256-b0F1l5DWUbelgWNYG7B67EHK1a5Q/K00GP0qIOKIf/4=";
  };

  postPatch = ''
    substituteInPlace test/test_{ad2,devices,messages}.py \
      --replace-fail assertEquals assertEqual
  '';

  build-system = [ setuptools-scm ];

  dependencies = [
    pyftdi
    pyopenssl
    pyserial
    pyusb
  ];

  nativeCheckInputs = [
    mock
    pytestCheckHook
  ];

  disabledTests = [
    # Socket issue, https://github.com/nutechsoftware/alarmdecoder/issues/45
    "test_ssl"
    "test_ssl_exception"
  ];

  pythonImportsCheck = [ "alarmdecoder" ];

  meta = {
    description = "Python interface for the Alarm Decoder (AD2USB, AD2SERIAL and AD2PI) devices";
    homepage = "https://github.com/nutechsoftware/alarmdecoder";
    changelog = "https://github.com/nutechsoftware/alarmdecoder/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
