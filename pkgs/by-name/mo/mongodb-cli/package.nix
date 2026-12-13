{
  stdenv,
  fetchFromGitHub,
  lib,
  buildGoModule,
  installShellFiles,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "mongodb-cli";
  version = "2.0.12";

  src = fetchFromGitHub {
    owner = "mongodb";
    repo = "mongodb-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RwRfJCibOpyP8yuxGiFTPGurq+VffWuy6nlu7UG3IiA=";
  };

  vendorHash = "sha256-83RcJ0bAxYKpeZ4FDxN5UII5/+bWiW9JT/gktuWiMCA=";

  subPackages = [ "cmd/mongocli" ];

  nativeBuildInputs = [ installShellFiles ];
  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for shell in bash fish zsh; do
      installShellCompletion --cmd mongocli "--$shell" <("$out/bin/mongocli" completion "$shell")
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Manage your MongoDB via ops manager and cloud manager";
    homepage = "https://github.com/mongodb/mongodb-cli";
    changelog = "https://www.mongodb.com/docs/mongocli/current/release-notes/#mongodb-cli-${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.iamanaws ];
    mainProgram = "mongocli";
  };
})
