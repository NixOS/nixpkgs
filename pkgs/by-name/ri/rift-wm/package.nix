{
  lib,
  rustPlatform,
  fetchFromGitHub,
  apple-sdk,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rift-wm";
  version = "0.9.6";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "acsandmann";
    repo = "rift";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bx0vQN4wFDe+tUjVxbkx2Tz4FOoBxrJf1XxrqXzeCw8=";
  };

  nativeBuildInputs = [
    apple-sdk
  ];

  cargoHash = "sha256-GcFJFUOvCHw4MYhUrN8BHrPd6/NmDBZV7rzm7oGO4BU=";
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
