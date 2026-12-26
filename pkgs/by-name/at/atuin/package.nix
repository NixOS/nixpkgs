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
  version = "18.28.0";

  src = fetchFromGitHub {
    owner = "atuinsh";
    repo = "atuin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-J2AeVX58Sfl0WgbAJMfhv7OL3vPsF46LpvTyKqZ6KL0=";
  };

  cargoHash = "sha256-jStFR1P+qEoUj1ibrV0f6yn1j9zptkEq57o0EORx7dU=";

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

  # Required when cross compiling because pkg-config-rs can't use PKG_CONFIG_PATH_FOR_BUILD directly:
  # https://github.com/rust-lang/pkg-config-rs/issues/139
  preConfigure = lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
    export PKG_CONFIG_PATH_${lib.toLower stdenv.buildPlatform.rust.cargoEnvVarTarget}="$PKG_CONFIG_PATH_FOR_BUILD"
  '';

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
