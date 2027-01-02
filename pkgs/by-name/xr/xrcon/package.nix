{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xrcon";
  version = "1.0.2";

  src = fetchFromGitHub {
    owner = "DerGrumpf";
    repo = "xrcon-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qmimFNGISQYLMeNptFduemkHjc1miH0Iaz0Tohs3ovU=";
  };

  cargoHash = "sha256-ZTOr60HgKDrZEHENdL1XJATEel5/OROZxYjYN1LcvlQ=";

  __structuredAttrs = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rcon client for Xonotic (DarkPlaces rcon protocol)";
    homepage = "https://github.com/DerGrumpf/xrcon-rs";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ DerGrumpf ];
    mainProgram = "xrcon";
  };
})
