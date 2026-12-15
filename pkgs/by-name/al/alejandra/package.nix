{
  lib,
  rustPlatform,
  fetchFromGitHub,
  testers,
  alejandra,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alejandra";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "kamadorueda";
    repo = "alejandra";
    tag = finalAttrs.version;
    hash = "sha256-GKZA9Sa4/toSoecdqJnW44xiT7TeE7yX15d65FyM8tE=";
  };

  cargoHash = "sha256-4K39gE+mam2nrdwQAJi82E9h6oV1MNsnejNFTJJfU1w=";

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
