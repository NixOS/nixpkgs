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
  version = "0.53.0";

  src = fetchFromGitHub {
    owner = "fakiolinho";
    repo = "pq-doctor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Vt+luI+chSw0Oi7D6DS3b779emi1Pe62NzMR6sSwaac=";
  };

  cargoHash = "sha256-sVpozrIYVqnsCwRJAZ9wIX8fLJTSLUsyZerhAjKE7g4=";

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
