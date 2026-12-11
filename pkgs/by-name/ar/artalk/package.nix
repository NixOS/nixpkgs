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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.10.1";
=======
<<<<<<< HEAD
  version = "2.10.1";
=======
  version = "2.10.1-unstable-2026-12-07";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.10.1-unstable-2026-12-07";
=======
  version = "2.10.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ArtalkJS";
    repo = "artalk";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${finalAttrs.version}";
    hash = "sha256-4usppJGMfKRChSfDcXgouXtHiwaO+xNwyt9aIvpRjN4=";
  };

  vendorHash = "sha256-xSIkJKlWGbdBlez7jPaoeHuYbyO+2237sZ/yxjUcHf8=";

  ldflags = [
    "-s"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "4608ed520ac7f21058b877f27e6fa8e23c094269";
    hash = "sha256-xRUmpcGPAMsb+0UpVB//hDOCpcq1IQnrhyX0VvKER4A=";
  };

  vendorHash = "sha256-OMTCC+gADYwyvpGnzq24X2TG2TtdByXL8tPCFTYmUzU=";

  ldflags = [
    "-s"
    "-X github.com/artalkjs/artalk/v2/internal/config.Version=v${finalAttrs.version}"
    "-X github.com/artalkjs/artalk/v2/internal/config.buildCommitHash=${finalAttrs.src.rev}"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    tag = "v${finalAttrs.version}";
    hash = "sha256-4usppJGMfKRChSfDcXgouXtHiwaO+xNwyt9aIvpRjN4=";
  };

  vendorHash = "sha256-xSIkJKlWGbdBlez7jPaoeHuYbyO+2237sZ/yxjUcHf8=";

  ldflags = [
    "-s"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    changelog = "https://github.com/ArtalkJS/Artalk/releases/tag/v${finalAttrs.version}";
=======
<<<<<<< HEAD
    changelog = "https://github.com/ArtalkJS/Artalk/releases/tag/v${finalAttrs.version}";
=======
    changelog = "https://github.com/ArtalkJS/Artalk/compare/v2.10.1...${finalAttrs.src.rev}";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    changelog = "https://github.com/ArtalkJS/Artalk/compare/v2.10.1...${finalAttrs.src.rev}";
=======
    changelog = "https://github.com/ArtalkJS/Artalk/releases/tag/v${finalAttrs.version}";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ moraxyc ];
    mainProgram = "artalk";
  };
})
