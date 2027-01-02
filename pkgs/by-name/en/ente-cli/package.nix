{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
  pkg-config,
  dbus,
  aws-lc,
  sqlcipher,
  procps,
  python3,
  stdenv,
  testers,
  tzdata,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ente-cli";
  version = "0.4.10";

  src = fetchFromGitHub {
    owner = "ente";
    repo = "ente";
    tag = "ente-cli-v${finalAttrs.version}";
    hash = "sha256-7kCCd6pUqj1Zv+rdPuL1vM/OBS9NgGDrH//wEAe8qS8=";
    sparseCheckout = [ "rust" ];
  };

  sourceRoot = "${finalAttrs.src.name}/rust";
  cargoHash = "sha256-/wHVrH2UYInrAQbAAHQBvfjOqfehhOYwyWNVfCG34MI=";
  cargoBuildFlags = [
    "-p"
    "ente-cli"
  ];
  cargoTestFlags = [
    "-p"
    "ente-cli"
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];
  buildInputs = [
    aws-lc
    sqlcipher
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux dbus;
  nativeCheckInputs = [ python3 ] ++ lib.optional stdenv.buildPlatform.isLinux procps;

  __darwinAllowLocalNetworking = true;

  # Chrono looks up named timezones in hard-coded system directories.
  postPatch = ''
    substituteInPlace "$cargoDepsCopy"/*/chrono-*/src/offset/local/{unix.rs,tz_info/timezone.rs} \
      --replace-fail '"/usr/share/zoneinfo"' '"${tzdata}/share/zoneinfo"'
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ente \
      --bash <($out/bin/ente completion bash) \
      --fish <($out/bin/ente completion fish) \
      --zsh <($out/bin/ente completion zsh)
  '';

  passthru = {
    tests.version = testers.testVersion { package = finalAttrs.finalPackage; };
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "ente-cli-v(.+)"
      ];
    };
  };

  meta = {
    description = "Command-line client for Ente";
    homepage = "https://ente.com/help/cli/";
    changelog = "https://github.com/ente/ente/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ zi3m5f ];
    mainProgram = "ente";
  };
})
