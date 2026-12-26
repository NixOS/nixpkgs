{
  lib,
  buildGoModule,
  callPackage,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
  nixosTests,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "artalk";
  version = "2.10.1-unstable-2026-12-07";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ArtalkJS";
    repo = "artalk";
    rev = "4608ed520ac7f21058b877f27e6fa8e23c094269";
    hash = "sha256-xRUmpcGPAMsb+0UpVB//hDOCpcq1IQnrhyX0VvKER4A=";
  };

  vendorHash = "sha256-OMTCC+gADYwyvpGnzq24X2TG2TtdByXL8tPCFTYmUzU=";

  ldflags = [
    "-s"
    "-X github.com/artalkjs/artalk/v2/internal/config.Version=v${finalAttrs.version}"
    "-X github.com/artalkjs/artalk/v2/internal/config.buildCommitHash=${finalAttrs.src.rev}"
  ];

  preConfigure = ''
    cp -r ${finalAttrs.passthru.frontend}/* ./public
  '';

  env.CGO_ENABLED = 0;

  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook
  ];

  # TestAuthSSOExchange
  __darwinAllowLocalNetworking = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd artalk \
      --bash <($out/bin/artalk completion bash) \
      --fish <($out/bin/artalk completion fish) \
      --zsh <($out/bin/artalk completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "XDG_DATA_HOME" ];
  preVersionCheck = "XDG_DATA_HOME=$TMPDIR";

  passthru = {
    tests = {
      inherit (nixosTests) artalk;
    };
    frontend = callPackage ./frontend.nix { artalk = finalAttrs.finalPackage; };
    updateScript = nix-update-script { extraArgs = [ "--subpackage=frontend" ]; };
  };

  meta = {
    description = "Self-hosted comment system";
    homepage = "https://github.com/ArtalkJS/Artalk";
    changelog = "https://github.com/ArtalkJS/Artalk/compare/v2.10.1...${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ moraxyc ];
    mainProgram = "artalk";
  };
})
