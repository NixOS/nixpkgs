{
  lib,
  fetchFromGitHub,
  rustPlatform,
  testers,
  nix-update-script,
  biscuit-cli,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "biscuit-cli";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "eclipse-biscuit";
    repo = "biscuit-cli";
    tag = finalAttrs.version;
    sha256 = "sha256-66aeSWH2z8Cg1csSjhWel7CdcWBOfDN36zffydO9sdQ=";
  };

  cargoHash = "sha256-g9E8dKHLNeqNkvMuT/Gz5s1LAMpkLw+JbIUQNpvgfw8=";

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      inherit (finalAttrs) version;
      package = biscuit-cli;
      command = "biscuit --version";
    };
  };

  meta = {
    description = "CLI to generate and inspect biscuit tokens";
    homepage = "https://www.biscuitsec.org/";
    maintainers = with lib.maintainers; [ shlevy ];
    license = lib.licenses.bsd3;
    mainProgram = "biscuit";
  };
})
