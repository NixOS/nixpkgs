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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.69";
=======
<<<<<<< HEAD
  version = "0.0.69";
=======
  version = "0.0.71";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.71";
=======
  version = "0.0.69";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Bengerthelorf";
    repo = "pikpaktui";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-sik2x/DkvQ2TKK4q7o4Md52G940Q5xbzxzEnFCbHMC4=";
  };

  cargoHash = "sha256-uAdszC084Q9wHwScnkQ057Ieeni13/n94inAYE+zWnY=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-ZAvmHJ/vyN6qjb+Lq2VTQbkzojyXsrKBCFoHnbhguOY=";
  };

  cargoHash = "sha256-gX0Uxt0/9NoAN+rzRQEcYZRkjXxYNkATidzSn2xVRZQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-sik2x/DkvQ2TKK4q7o4Md52G940Q5xbzxzEnFCbHMC4=";
  };

  cargoHash = "sha256-uAdszC084Q9wHwScnkQ057Ieeni13/n94inAYE+zWnY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
