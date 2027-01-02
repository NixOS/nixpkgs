{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  makeBinaryWrapper,
  libgit2,
  openssl,
  aws-lc,
  zstd,
  buildPackages,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pixi";
  version = "0.87.0";

  src = fetchFromGitHub {
    owner = "prefix-dev";
    repo = "pixi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HFj9298fW5GvTF/+Nd3f9RmcvTpuTRiRQaC+kOamibI=";
  };

  cargoHash = "sha256-1caMFh6gWxVoyE4w/guRUt3W0aEq9GyGG7Rw8U7I2PI=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
    makeBinaryWrapper
  ];

  buildInputs = [
    libgit2
    openssl
    aws-lc
    zstd
  ];

  # As the version is updated, the number of failed tests continues to grow.
  doCheck = false;

  postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd pixi \
        --bash <(${emulator} $out/bin/pixi completion --shell bash) \
        --fish <(${emulator} $out/bin/pixi completion --shell fish) \
        --nushell <(${emulator} $out/bin/pixi completion --shell nushell) \
        --zsh <(${emulator} $out/bin/pixi completion --shell zsh)
    ''
  );

  postFixup = ''
    wrapProgram $out/bin/pixi --set-default PIXI_TLS_ROOT_CERTS system
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Package management made easy";
    homepage = "https://pixi.sh/";
    changelog = "https://pixi.prefix.dev/latest/CHANGELOG/";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      esteve
      xiaoxiangmoe
    ];
    mainProgram = "pixi";
  };
})
