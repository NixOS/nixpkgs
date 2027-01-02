{
  lib,
  fetchFromGitHub,
  rustPlatform,
  stdenv,
  testers,
  hwatch,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "hwatch";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "blacknon";
    repo = "hwatch";
    tag = finalAttrs.version;
    hash = "sha256-4Dgaf5UqcE/FDifoVlSWa8agf1VBrr9aJ/1NaryX3aw=";
  };

  cargoHash = "sha256-QB7+Xx7nCVXCgu333AqW2gLBz1AetlA4NAtOERSQIDk=";

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd hwatch --"$shell" <("$out/bin/hwatch" --completion "$shell")
    done
  '';

  passthru.tests.version = testers.testVersion {
    package = hwatch;
  };

  meta = {
    description = "Modern alternative to the watch command";
    longDescription = ''
      A modern alternative to the watch command, records the differences in
      execution results and can check this differences at after.
    '';
    homepage = "https://github.com/blacknon/hwatch";
    changelog = "https://github.com/blacknon/hwatch/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "hwatch";
  };
})
