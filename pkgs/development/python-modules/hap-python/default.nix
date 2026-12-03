{
  lib,
  base36,
  buildPythonPackage,
  chacha20poly1305-reuseable,
  cryptography,
  fetchFromGitHub,
  h11,
  ifaddr,
  orjson,
  pylibsrtp,
  pyopenssl,
  pyqrcode,
  pytest-asyncio,
  pytest-timeout,
  pytestCheckHook,
  pythonAtLeast,
  setuptools,
  zeroconf,
}:

buildPythonPackage (finalAttrs: {
  pname = "hap-python";
  version = "5.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ikalchev";
    repo = "HAP-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZCsiTps8fjVGV4tRUIN4Ue+opB4B0mRgvmvmm1CzOHQ=";
  };

  build-system = [ setuptools ];

  dependencies = [
    chacha20poly1305-reuseable
    cryptography
    h11
    orjson
    pylibsrtp
    zeroconf
  ];

  optional-dependencies = {
    QRCode = [
      base36
      pyqrcode
    ];
    Talkback = [ ];
    WebRTC = [
      ifaddr
      pyopenssl
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-timeout
    pytestCheckHook
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "pyhap" ];

  #disabledTests = lib.optionals (pythonAtLeast "3.14") [
  #  # https://github.com/ikalchev/HAP-python/issues/490
  #  "test_start_from_sync"
  #];

  meta = {
    description = "HomeKit Accessory Protocol implementation";
    homepage = "https://github.com/ikalchev/HAP-python";
    changelog = "https://github.com/ikalchev/HAP-python/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ oro ];
  };
})
