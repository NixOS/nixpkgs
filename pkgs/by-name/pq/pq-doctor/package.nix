{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  installShellFiles,
  inetutils,
  pkg-config,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pq-doctor";
  version = "0.58.0";

  src = fetchFromGitHub {
    owner = "fakiolinho";
    repo = "pq-doctor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8PBvJxxIaxlGDodS3EqK4nLNBWhooiDv8PwWhi4DNL8=";
  };

  cargoHash = "sha256-mtIOcYua/d2BrrfsShoo7IwbfXqfGtmWkmFI9BandLI=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeCheckInputs = [ inetutils ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd pq-doctor \
      --bash <($out/bin/pq-doctor completions bash) \
      --fish <($out/bin/pq-doctor completions fish) \
      --zsh <($out/bin/pq-doctor completions zsh)
    $out/bin/pq-doctor man > pq-doctor.1
    installManPage pq-doctor.1
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Post-quantum readiness audit for hosts, endpoints, containers, Kubernetes and clouds";
    homepage = "https://fakiolinho.github.io/pq-doctor/";
    changelog = "https://github.com/fakiolinho/pq-doctor/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fakiolinho ];
    mainProgram = "pq-doctor";
    platforms = lib.platforms.unix;
  };
})
