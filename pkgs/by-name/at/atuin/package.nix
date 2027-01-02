{
  lib,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
  nixosTests,
  openssl,
  zstd,
  sqlite,
  pkg-config,
  rustPlatform,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "atuin";
  version = "18.29.0";

  src = fetchFromGitHub {
    owner = "atuinsh";
    repo = "atuin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ViD00kcxumxRiemerHPudtRfXId6fEM3lSKgDaZ9Iyo=";
  };

  cargoHash = "sha256-flLBYaDAOBFKqLPIJq812Ba4zAMF+PQqctUUKRoZk2w=";

  # atuin's default features include 'check-updates', which do not make sense
  # for distribution builds. List all other default features.
  # see https://github.com/atuinsh/atuin/blob/main/crates/atuin/Cargo.toml#L42
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "ai"
    "client"
    "clipboard"
    "daemon"
    "pty-proxy"
    "sync"
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  depsBuildBuild = [
    pkg-config
    openssl
    sqlite
  ];

  # Required when cross compiling because of pkg-config-rs issue
  # https://github.com/rust-lang/pkg-config-rs/issues/139
  env.HOST_PKG_CONFIG = "pkg-config";

  buildInputs = [
    openssl
    zstd
    sqlite
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd atuin \
      --bash <($out/bin/atuin gen-completions -s bash) \
      --fish <($out/bin/atuin gen-completions -s fish) \
      --nushell <($out/bin/atuin gen-completions -s nushell) \
      --zsh <($out/bin/atuin gen-completions -s zsh)
  '';

  # Many tests are timing-sensitive or flaky
  doCheck = false;

  passthru = {
    tests = {
      inherit (nixosTests) atuin atuin-programs atuin-default-settings;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Replacement for a shell history which records additional commands context with optional encrypted synchronization between machines";
    homepage = "https://github.com/atuinsh/atuin";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      SuperSandro2000
      sciencentistguy
      _0x4A6F
      rvdp
    ];
    mainProgram = "atuin";
  };
})
