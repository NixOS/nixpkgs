{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  openssl,
  sqlite,
  bashInteractive,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pikpaktui";
  version = "0.0.69";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Bengerthelorf";
    repo = "pikpaktui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sik2x/DkvQ2TKK4q7o4Md52G940Q5xbzxzEnFCbHMC4=";
  };

  cargoHash = "sha256-uAdszC084Q9wHwScnkQ057Ieeni13/n94inAYE+zWnY=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  env.OPENSSL_NO_VENDOR = 1;

  buildInputs = [
    openssl
    sqlite
  ];

  postPatch = ''
    substituteInPlace src/cmd/completions.rs \
      --replace-fail "/bin/bash" "${lib.getExe bashInteractive}"
  '';

  nativeCheckInputs = [ bashInteractive ];

  __darwinAllowLocalNetworking = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd pikpaktui \
      --bash <($out/bin/pikpaktui completions bash) \
      --zsh <($out/bin/pikpaktui completions zsh) \
      --fish <($out/bin/pikpaktui completions fish)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "TUI and CLI client for PikPak cloud storage";
    homepage = "https://app.snaix.homes/pikpaktui/";
    downloadPage = "https://github.com/Bengerthelorf/pikpaktui/releases";
    license = lib.licenses.asl20;
    mainProgram = "pikpaktui";
    maintainers = with lib.maintainers; [ chillcicada ];
  };
})
