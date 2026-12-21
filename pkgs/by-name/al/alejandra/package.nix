{
  lib,
  rustPlatform,
  fetchFromGitHub,
  testers,
  alejandra,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alejandra";
  version = "6.1.0";

  src = fetchFromGitHub {
    owner = "kamadorueda";
    repo = "alejandra";
    tag = finalAttrs.version;
    hash = "sha256-CJO2R6hQXqkFpcwoIhQvyVaXXmZ/gxWg+4fG+FW5h64=";
  };

  cargoHash = "sha256-JveBYTyr4fnU3JVz0OvXUn845G4sn9LRL9uPMA2keuA=";

  passthru.tests = {
    version = testers.testVersion { package = alejandra; };
  };

  meta = {
    description = "Uncompromising Nix Code Formatter";
    homepage = "https://github.com/kamadorueda/alejandra";
    changelog = "https://github.com/kamadorueda/alejandra/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.unlicense;
    maintainers = with lib.maintainers; [
      _0x4A6F
      kamadorueda
      sciencentistguy
    ];
    mainProgram = "alejandra";
  };
})
