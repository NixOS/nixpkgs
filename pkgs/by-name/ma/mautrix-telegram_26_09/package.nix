# Pinned intermediate Go release kept solely for migrating databases from the
# legacy Python mautrix-telegram bridge (0.15.3). Upstream removed the Python
# database migration in 26.10.
{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-telegram";
  version = "26.09";
  tag = "v0.2609.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "telegram";
    inherit (finalAttrs) tag;
    hash = "sha256-M8kQap14MRh3tlqOe7JxLkJlsNsJY/COztv0AqvdgF0=";
  };

  vendorHash = "sha256-qW/v/QmhQRF2SAMUNXE2mfVGVEp+DU3gESWVRKHqfGM=";

  subPackages = [ "cmd/mautrix-telegram" ];

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  # Avoid the insecure libolm dependency; goolm became the default in later releases.
  tags = [ "goolm" ];

  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    homepage = "https://github.com/mautrix/telegram";
    description = "Matrix-Telegram hybrid puppeting/relaybot bridge (26.09, for migrating from the Python bridge)";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      bartoostveen
      nyanloutre
      nickcao
      logn
    ];
    mainProgram = "mautrix-telegram";
  };
})
