{
  lib,
  fetchFromGitHub,
  rustPlatform,

  earthlyls,
  nix-update-script,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "earthlyls";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "glehmann";
    repo = "earthlyls";
    rev = finalAttrs.version;
    hash = "sha256-myiV8BRHWanr67vIYK2ihsh+U5dWoQPOnghTzJS3yqA=";
  };

  cargoHash = "sha256-j6NZiHs7y9SNRjYxnk75Baa3QkaPmmwi7ehsqkhiItE=";

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion { package = earthlyls; };
  };

  meta = {
    description = "Earthly language server";
    homepage = "https://github.com/glehmann/earthlyls";
    changelog = "https://github.com/glehmann/earthlyls/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "earthlyls";
    maintainers = [ ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
