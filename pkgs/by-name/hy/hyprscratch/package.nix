{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hyprscratch";
  version = "0.7.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sashetophizika";
    repo = "hyprscratch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2H/lRPX8jREzr99ZNv9do7ChdfcvdptSpugRpEiiY5o=";
  };

  cargoHash = "sha256-LtSVnPII86nIR+hIaiTGL0KL2ykVEPC6mZ1SmgimGtY=";

  nativeBuildInputs = [ versionCheckHook ];

  postInstall = ''
    mkdir -p $out/share/hypr
    $out/bin/hyprscratch install-lua $out/share/hypr/hyprscratch.lua
  '';

  passthru.updateScript = nix-update-script { };

  checkFlags = [ "skip=scratchpad::tests::test_named_workspace" ];
  doInstallCheck = true;

  meta = {
    description = "Improved scratchpad functionality for Hyprland";
    homepage = "https://github.com/sashetophizika/hyprscratch";
    changelog = "https://github.com/sashetophizika/hyprscratch/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ pierreborine ];
    mainProgram = "hyprscratch";
  };
})
