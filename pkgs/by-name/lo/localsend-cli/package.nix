{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "localsend-cli";
  version = "1.19.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "localsend";
    repo = "localsend";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9HDKDdYhiDow71C3xlgkBNnTFKM18QoTa3YADh6Dz88=";
  };

  cargoHash = "sha256-Wkkn+gpYcvmYTVejwuq9PfVsfFm3IwwZQpRUuC7Ir8M=";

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
