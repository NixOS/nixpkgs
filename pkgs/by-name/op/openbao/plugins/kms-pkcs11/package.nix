{
  lib,
  fetchFromGitHub,
  mkOpenbaoPlugin,
}:

mkOpenbaoPlugin (finalAttrs: {
  plugin = "kms-pkcs11";
  pluginType = "kms";
  pluginName = "pkcs11";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "openbao";
    repo = "openbao-plugins";
    tag = "kms-pkcs11-v${finalAttrs.version}";
    hash = "sha256-9OreEmEBkfO9b6+dw69/3OW1r63LHFVL2HL1ZNW7ljU=";
  };

  vendorHash = "sha256-7fePAtHh5jSNOJkGMvJfo29Umokztsgylu0h2E+IXLM=";

  meta = {
    description = "OpenBao KMS plugin for Auto Unseal and External Keys via PKCS#11";
    maintainers = with lib.maintainers; [ kranzes ];
  };
})
