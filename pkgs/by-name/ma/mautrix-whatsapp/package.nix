{
  lib,
  nix-update-script,
  buildGoModule,
  fetchFromGitHub,
  testers,
  mautrix-whatsapp,
  olm,
  # This option enables the use of an experimental pure-Go implementation of
  # the Olm protocol instead of libolm for end-to-end encryption. Using goolm
  # is not recommended by the mautrix developers, but they are interested in
  # people trying it out in non-production-critical environments and reporting
  # any issues they run into.
  withGoolm ? false,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-whatsapp";
  version = "26.12";
  tag = "v0.2612.0";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "whatsapp";
    inherit (finalAttrs) tag;
    hash = "sha256-9876F5g9mVCOjRGOjGDE73aDvyhf3BoPBFOnKpjor5M=";
  };

  buildInputs = lib.optional (!withGoolm) olm;
  tags = lib.optional (!withGoolm) "libolm";

  vendorHash = "sha256-wKhwwUMlRWqz2snzlfqp2EwabQuus3ZhHpzIf3g2Mes=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = mautrix-whatsapp;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    homepage = "https://github.com/mautrix/whatsapp";
    description = "Matrix-WhatsApp puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      vskilet
      ma27
      chvp
      SchweGELBin
      logn
    ];
    mainProgram = "mautrix-whatsapp";
  };
})
