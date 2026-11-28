{
  lib,
  stdenv,
  nix-update-script,
  buildGoModule,
  fetchFromGitHub,
  olm,
  withGoolm ? false,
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

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  buildInputs = (lib.optional (!withGoolm) olm) ++ [ stdenv.cc.cc.lib ];

  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };
  };

  tags = lib.optional withGoolm "goolm";

  meta = {
    homepage = "https://github.com/mautrix/telegram";
    description = "Matrix-Telegram hybrid puppeting/relaybot bridge";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      bartoostveen
      nyanloutre
      nickcao
    ];
    mainProgram = "mautrix-telegram";
  };
})
