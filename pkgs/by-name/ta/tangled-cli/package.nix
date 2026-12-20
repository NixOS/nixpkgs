{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromTangled,
  pkg-config,
  aws-lc,
  cacert,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
  writableTmpDirAsHomeHook,
}:

# tangled-sdk overflows the query depth limit with rustc 1.99
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tangled-cli";
  version = "0.1.0";
  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:j5hmlfdrwkvtxm7cjmu7j2is";
    tag = "cli-v${finalAttrs.version}";
    hash = "sha256-lEAKVEA6cCJab7mq4MaxKnunr6sYRS87QHDFXY0hxpk=";
  };

  cargoHash = "sha256-qtWNeNvYx1h0VozVropwbPbzhNKmTmIwxKA12AKJ2V4=";

  cargoBuildFlags = [
    "--package"
    "tangled-cli"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeCheckInputs = [
    cacert
    writableTmpDirAsHomeHook
  ];

  # Tests start wiremock servers on localhost
  __darwinAllowLocalNetworking = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    generate() { HOME=$TMPDIR "$out/bin/tangled" __generate "$@"; }
    for shell in bash zsh fish; do
      generate completions "$shell" completions
    done
    installShellCompletion --cmd tangled \
      --bash completions/tangled.bash \
      --zsh completions/_tangled \
      --fish completions/tangled.fish
    generate man man
    installManPage man/*
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=cli-v(.*)" ];
  };

  meta = {
    description = "Work with Tangled repositories, issues and pull requests from the terminal";
    homepage = "https://tangled.org/tangled.org/core";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ esteve ];
    mainProgram = "tangled";
  };
})
