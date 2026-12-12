{
  lib,
  aiohttp,
  aiomqtt,
  buildPythonPackage,
  cachetools,
  cryptography,
  darwin,
  defusedxml,
  docker,
  fetchFromGitHub,
  orjson,
  pkg-config,
  pycountry,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-codspeed,
  pytestCheckHook,
  pythonOlder,
  rustPlatform,
  syrupy,
  testfixtures,
  pkgsHostTarget,
  stdenv,
  xz,
}:

buildPythonPackage (finalAttrs: {
  pname = "deebot-client";
  version = "18.7.0";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "DeebotUniverse";
    repo = "client.py";
    tag = finalAttrs.version;
    hash = "sha256-Eqq/4YruOxtgIeoHX0XedUCk1gf+KLN1uEhgAsGzSQk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-zbwQgI+fXn2xVwbunt5cq5vykBgE0cUR/7tpBPyfJ/I=";
  };

  nativeBuildInputs = [
    pkg-config
    pyprojectVersionPatchHook
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # maturin signs copied shared libraries
    darwin.sigtool
  ];

  buildInputs = [
    pkgsHostTarget.zstd
    xz
  ];

  pythonRelaxDeps = [
    "cryptography"
  ];

  dependencies = [
    aiohttp
    aiomqtt
    cachetools
    cryptography
    defusedxml
    orjson
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    docker
    pycountry
    pytest-asyncio
    pytest-codspeed
    pytestCheckHook
    syrupy
    testfixtures
  ];

  preCheck = ''
    rm -rf deebot_client
  '';

  pythonImportsCheck = [ "deebot_client" ];

  disabledTests = [
    # Tests require running container
    "test_last_message_received_at"
    "test_client_bot_subscription"
    "test_client_reconnect_manual"
    "test_p2p_success"
    "test_p2p_not_supported"
    "test_p2p_data_type_not_supported"
    "test_p2p_to_late"
    "test_p2p_parse_error"
    "test_mqtt_task_exceptions"
    "test_mqtt_task_exceptions"
    "test_client_reconnect_on_broker_error"
  ];

  meta = {
    description = "Deebot client library";
    homepage = "https://github.com/DeebotUniverse/client.py";
    changelog = "https://github.com/DeebotUniverse/client.py/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ fab ];
  };
})
