{
  fetchFromTangled,
  installShellFiles,
  lib,
  nix-update-script,
  rustPlatform,
  stdenv,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "any2nix-cli";
  version = "0.1.4";
  __structuredAttrs = true;
  src = fetchFromTangled {
    did = "did:plc:6apx5fp53feyw3wp45cs3qm3";
    tag = "${finalAttrs.pname}-v${finalAttrs.version}";
    hash = "sha256-nL07U3D3TS6gz1/yRVrk7Zb7hHdDEB4vVBuRHLlA2xo=";
  };
  cargoHash = "sha256-hkk5gnRl+H/RxrbTAouqDqZhv8yttbWXwFD/F01JdIg=";
  buildAndTestSubdir = "any2nix-cli";
  nativeBuildInputs = [
    installShellFiles
  ];
  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;
  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $out/bin/any2nix --man > any2nix.1
    installManPage any2nix.1
    installShellCompletion --cmd any2nix \
      --bash <($out/bin/any2nix --completions bash) \
      --zsh <($out/bin/any2nix --completions zsh) \
      --fish <($out/bin/any2nix --completions fish)
  '';
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=${finalAttrs.pname}-v(.*)" ];
  };
  meta = {
    description = "Command-line interface for translating from various formats to Nix";
    homepage = "https://tangled.org/gs-101.dev/any2nix";
    changelog = "https://tangled.org/gs-101.dev/any2nix/tags/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Plus
    ];
    mainProgram = "any2nix";
    maintainers = with lib.maintainers; [
      gs-101
    ];
  };
})
