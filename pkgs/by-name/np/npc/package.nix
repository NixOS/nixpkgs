{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  git,
  nix,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "npc";
  version = "1.0.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samestep";
    repo = "npc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VNIgY/amE1oaGX4I2uxDs/pOQHxoeTAQoly1WaH3kVc=";
  };

  cargoHash = "sha256-ruMSnrpt3yZ7wk8cZ1kPrtIEtwKJjPsf899/x+SUic0=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  env = {
    GIT_BIN = lib.getExe git;
    NIX_BIN = lib.getExe nix;
  };

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Nixpkgs channel history CLI";
    homepage = "https://github.com/samestep/npc";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      samestep
      me-and
    ];
  };
})
