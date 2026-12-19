{
  lib,
  stdenv,
  nix-update-script,
  buildGoModule,
  fetchFromGitHub,
  olm,
  nixosTests,
  withGoolm ? false,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-telegram";
  version = "26.11";
  tag = "v0.2611.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "telegram";
    inherit (finalAttrs) tag;
    hash = "sha256-z3jfjQyh47scBjHNThLn5DluSSS4fT21NAibWyD5Iqc=";
  };

  vendorHash = "sha256-byvTXR7gy6b/TIVfJ8bwMC/D9vqn6iwjoxBE1gkBNBc=";

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  buildInputs = (lib.optional (!withGoolm) olm) ++ [ stdenv.cc.cc.lib ];

  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };
    tests.mautrix-telegram = nixosTests.mautrix-telegram;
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
      logn
    ];
    mainProgram = "mautrix-telegram";
  };
})
