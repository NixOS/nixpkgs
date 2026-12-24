{
  lib,
  buildGoModule,
  fetchFromCodeberg,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "hydroxide";
  version = "0.2.33";

  src = fetchFromCodeberg {
    owner = "emersion";
    repo = "hydroxide";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HwnF2Q1380GldXAKMupfqC8y+rlW109cy9dQPJBFPGc=";
  };

  vendorHash = "sha256-wLkdLcaXuE/LdoF6V2STB1Mv4nfmgIwXVH7bmOvUWNY=";

  doCheck = false;

  subPackages = [ "cmd/hydroxide" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Third-party, open-source ProtonMail bridge";
    homepage = "https://codeberg.org/emersion/hydroxide";
    license = lib.licenses.mit;
    mainProgram = "hydroxide";
    maintainers = with lib.maintainers; [ kamadorueda ];
  };
})
