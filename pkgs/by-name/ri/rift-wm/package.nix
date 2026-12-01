{
  lib,
  rustPlatform,
  fetchFromGitHub,
  apple-sdk,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rift-wm";
  version = "0.9.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acsandmann";
    repo = "rift";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8BcnpksjZ2XdMnp4zuoHf4ppg6s2Z4ktntUG567P4hU=";
  };

  nativeBuildInputs = [
    apple-sdk
  ];

  cargoHash = "sha256-CyW6c0gXBvEudcNsqDVMHNXGe49+15Q6oxi39Jnu3TI=";
  useNextest = true; # CI uses nextest.

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tiling window manager for macos";
    homepage = "https://github.com/acsandmann/rift";
    changelog = "https://github.com/acsandmann/rift/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      KristijanZic
      eveeifyeve
    ];
    mainProgram = "rift";
    platforms = lib.platforms.darwin;
  };
})
