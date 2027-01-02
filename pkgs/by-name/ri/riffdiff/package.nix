{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  riffdiff,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "riffdiff";
  version = "3.7.1";

  src = fetchFromGitHub {
    owner = "walles";
    repo = "riff";
    tag = finalAttrs.version;
    hash = "sha256-gSPyxkAGEXFNz9upaF+e+NYPvkO7mcsBxQv2ULBTki4=";
  };

  cargoHash = "sha256-aVsrqHD0dXT3VH3GlQYJYk1I47FWmQK4xWK+9PmUg2A=";

  passthru = {
    tests.version = testers.testVersion { package = riffdiff; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Diff filter highlighting which line parts have changed";
    homepage = "https://github.com/walles/riff";
    changelog = "https://github.com/walles/riff/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      johnpyp
      getchoo
    ];
    mainProgram = "riff";
  };
})
