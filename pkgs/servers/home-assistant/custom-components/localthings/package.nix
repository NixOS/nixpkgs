{
  buildHomeAssistantComponent,
  cbor2,
  fetchFromGitHub,
  homeassistant,
  lib,
  pyopenssl,
  pytest-homeassistant,
  pytestCheckHook,
  smartthings-local,
}:

buildHomeAssistantComponent (finalAttrs: {
  owner = "mbillow";
  domain = "localthings";
  version = "0.43.0";

  src = fetchFromGitHub {
    owner = "mbillow";
    repo = "localthings";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AWDxsuzj+JcL7j9Q94Qn89Qp2+eLkMTTOP+hKW7Dcq0=";
  };

  dependencies = [
    cbor2
    pyopenssl
    smartthings-local
  ];

  nativeCheckInputs = [
    homeassistant
    pytest-homeassistant
    pytestCheckHook
  ]
  ++ homeassistant.getPackages "recorder" homeassistant.python3Packages;

  disabledTests = [
    "test_a_push_that_will_not_decode_is_kept_raw"
  ];

  meta = {
    changelog = "https://github.com/mbillow/localthings/releases/tag/${finalAttrs.src.tag}";
    description = "Local-control Home Assistant component that authenticates to newer-firmware Samsung devices and talks over CoAP-DTLS";
    homepage = "https://github.com/mbillow/localthings";
    maintainers = with lib.maintainers; [ Scrumplex ];
    license = lib.licenses.mit;
  };
})
