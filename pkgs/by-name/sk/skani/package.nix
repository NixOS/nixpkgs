{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "skani";
  version = "0.4.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "bluenote-1577";
    repo = "skani";
    tag = "v${finalAttrs.version}";
    hash = "sha256-V6F/M9GDtgdJeW243D6riBUG/1JXwTDmQYzx6siQC2M=";
  };

  cargoHash = "sha256-8mhFzc45ZB7cvKGp71E568gAfjg7TkV1sm2IimQGL20=";
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Accurate, fast average nucleotide identity (ANI) calculation for MAGs, genomes, and databases";
    homepage = "https://github.com/bluenote-1577/skani";
    changelog = "https://github.com/bluenote-1577/skani/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      wwinnett
    ];
    mainProgram = "skani";
  };
})
