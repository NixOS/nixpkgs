{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildNpmPackage rec {
  pname = "stylelint";
  version = "18.2.0";

  src = fetchFromGitHub {
    owner = "stylelint";
    repo = "stylelint";
    tag = version;
    hash = "sha256-iBMBWGjivq11kjYDSlk3mLFRXKCFyI093rU1j/52AqM=";
  };

  npmDepsHash = "sha256-SOi9xA0hAElM0SEHEOlu14n16jITzWy9JCIgRA4fKwU=";

  npmFlags = [ "--legacy-peer-deps" ];

  dontNpmBuild = true;

  passthru.updateScript = nix-update-script {
    # skip prerelease tags such as 18.0.0-next.0
    extraArgs = [ "--version-regex=^([0-9.]+)$" ];
  };

  meta = {
    description = "Mighty CSS linter that helps you avoid errors and enforce conventions";
    mainProgram = "stylelint";
    homepage = "https://stylelint.io";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kamadorueda ];
  };
}
