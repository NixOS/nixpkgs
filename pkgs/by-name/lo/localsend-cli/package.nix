{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "localsend-cli";
  version = "1.19.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "localsend";
    repo = "localsend";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o46tfQ0rgdp0wU2tAosWBIuGawN/BbFCSdQAnyGi8i4=";
  };

  cargoHash = "sha256-mWkDXIWDCGveJdMsKHYKJyXVRBouq1w88Unp4Kb0LpA=";

  buildAndTestSubdir = "cli";

  __darwinAllowLocalNetworking = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source cross-platform alternative to AirDrop (cli version)";
    homepage = "https://github.com/localsend/localsend";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ zendo ];
    mainProgram = "localsend-cli";
  };
})
