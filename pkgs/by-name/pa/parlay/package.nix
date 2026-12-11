{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "parlay";
  version = "0.11.1";

  src = fetchFromGitHub {
    owner = "snyk";
    repo = "parlay";
    rev = "v${finalAttrs.version}";
    hash = "sha256-JWhOjY90/L/tPHXvf5wrL1RfI3tsVd5GrlDZZqXDknA=";
  };

  vendorHash = "sha256-GRn4ZRbo1nRpZkFgu3vGbVXMnrvD1iF9fVheTGVLLBw=";

  passthru.updateScript = nix-update-script { };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Enriches SBOMs with data from third party services";
    homepage = "https://github.com/snyk/parlay";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      kiike
    ];
    mainProgram = "parlay";
    platforms = lib.platforms.unix;
  };
})
