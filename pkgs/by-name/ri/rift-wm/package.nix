{
  lib,
  rustPlatform,
  fetchFromGitHub,
  apple-sdk,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rift-wm";
  version = "0.9.5";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acsandmann";
    repo = "rift";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HjZZikASNTjsfmA8pj+1lNu0N2ORFyNevWE8sV1KT90=";
  };

  nativeBuildInputs = [
    apple-sdk
  ];

  cargoHash = "sha256-+ZwH33khRkXmXKgh3qdGOl2563ICifgcrYskOS1ScVU=";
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
