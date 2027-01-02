{
  lib,
  aws-lc,
  cacert,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  gitMinimal,
  installShellFiles,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  npmHooks,
  pkg-config,
  stdenv,
  versionCheckHook,
  xdg-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "diffle";
  version = "0.5.5";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "moritzwilksch";
    repo = "diffle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pWqNaioEUPdXKznKCVUp00++jCrujbXhDt8ExxI89Ks=";
  };

  cargoHash = "sha256-af4rWGIw61LeGb5lYdEZ7CflUju63jdAD1XDAlsLPxM=";

  # The Rust binary embeds the browser client, which is built with npm.
  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    hash = "sha256-9K/2AZId6+vClw9lVXwG7jbm8hLDCbHfeWxez619GW0=";
  };

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  preBuild = ''
    npm run build
  '';

  postInstall =
    lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd diffle \
        --bash <($out/bin/diffle completion --shell bash) \
        --fish <($out/bin/diffle completion --shell fish) \
        --zsh <($out/bin/diffle completion --shell zsh)
    ''
    # `diffle` opens the browser with `xdg-open` on Linux and `open` on Darwin,
    # where it ships with the system. Git itself runs in-process.
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapProgram $out/bin/diffle --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}
    '';

  # The test suites build real repositories with `git`. Building an HTTP
  # client loads the system's CA certificates, which the sandbox lacks.
  nativeCheckInputs = [
    cacert
    gitMinimal
  ];

  __darwinAllowLocalNetworking = true;

  # The watcher tests use FSEvents, which the Darwin sandbox blocks by default.
  sandboxProfile = ''
    (allow mach-lookup (global-name "com.apple.FSEvents"))
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Local Git diff reviewer in the browser";
    homepage = "https://diffle.app";
    changelog = "https://github.com/moritzwilksch/diffle/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      i-al-istannen
      pavelzw
      ytausch
    ];
    mainProgram = "diffle";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
