{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "neo-cowsay";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "Code-Hex";
    repo = "Neo-cowsay";
    rev = "v${finalAttrs.version}";
    hash = "sha256-YUNQwmesplyWSIJmu/wDSke68Uqhqxm1mrMPpU0or1g=";
  };

  __structuredAttrs = true;
  vendorHash = "sha256-wQQUNwSdagvu0y9WuU2rXSCJATEhYNN5tGNbo6TRoHo=";

  modRoot = "./cmd";

  doCheck = false;

  subPackages = [
    "cowsay"
    "cowthink"
  ];

  meta = {
    description = "Cowsay reborn, written in Go";
    homepage = "https://github.com/Code-Hex/Neo-cowsay";
    license =
      with lib.licenses;
      OR [
        artistic2
        gpl3Only
      ];
    mainProgram = "cowsay";
  };
})
