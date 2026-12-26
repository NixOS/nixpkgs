{
  lib,
  nix-update-script,
  nixosTests,
  buildGoModule,
  fetchFromGitHub,
  testers,
  mautrix-whatsapp,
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

  vendorHash = "sha256-wKhwwUMlRWqz2snzlfqp2EwabQuus3ZhHpzIf3g2Mes=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      version = testers.testVersion {
        package = mautrix-whatsapp;
        version = "v${finalAttrs.version}";
      };
      mautrix-whatsapp = nixosTests.mautrix-whatsapp;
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
