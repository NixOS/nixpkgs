{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ejson";
  version = "1.6.1";

  src = fetchFromGitHub {
    owner = "Shopify";
    repo = "ejson";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-kODtwNi9g7g/gX3jEII9BiftDlg7Gv4Q2JS1pvwjnDg=";
  };

  vendorHash = "sha256-/CN29g4MWLr7C4hFoJEt2CzSoU5lja90brZTkmUITaE=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Small library to manage encrypted secrets using asymmetric encryption";
    mainProgram = "ejson";
    license = lib.licenses.mit;
    homepage = "https://github.com/Shopify/ejson";
  };
})
