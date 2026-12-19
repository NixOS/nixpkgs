{
  buildGo127Module,
  buildPackages,
  fetchFromGitHub,
  fetchurl,
  installShellFiles,
  lib,
}:

let
  # Loop and lndclient require Go 1.27.5, newer than the packaged Go 1.27.4.
  buildGoModule = buildGo127Module.override (
    lib.optionalAttrs (lib.versionOlder buildPackages.go_1_27.version "1.27.5") {
      go = buildPackages.go_1_27.overrideAttrs {
        version = "1.27.5";
        src = fetchurl {
          url = "https://go.dev/dl/go1.27.5.src.tar.gz";
          hash = "sha256-cri6xmlmaxpycG8HA7q/iTbzFhg6/UzcR5rbKlmzR3k=";
        };
      };
    }
  );
in
buildGoModule (finalAttrs: {
  pname = "lightning-loop";
  version = "0.36.2-beta";

  src = fetchFromGitHub {
    owner = "lightninglabs";
    repo = "loop";
    rev = "v${finalAttrs.version}";
    hash = "sha256-7MiBjOB0EZrPbRfvN2MMXWoy3NPVM+xSYBfX6dkOQjE=";
  };

  vendorHash = "sha256-T4Xa7Y74Gg6tAiqwoLUGicbNvCMUS99JfeLgdFZey1o=";

  subPackages = [
    "cmd/loop"
    "cmd/loopd"
  ];

  env.CGO_ENABLED = 0;

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
  ];

  postInstall = ''
    installManPage docs/loop.1
  '';

  meta = {
    description = "Lightning Loop Client";
    homepage = "https://github.com/lightninglabs/loop";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      proofofkeags
      starius
    ];
  };
})
