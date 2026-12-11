{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "meshstack-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.12.0";
=======
<<<<<<< HEAD
  version = "0.12.0";
=======
  version = "0.13.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.13.0";
=======
  version = "0.12.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "meshcloud";
    repo = "meshstack-cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-TIO3fdUWfc9ZTgCQ7+9X2/fkGjlLelAfgXd5+iofVDQ=";
  };

  vendorHash = "sha256-ysQOO0vh9bzdao70d1QGO9Dh7R9FHYmrTolJ4qjz6mo=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-lVqDDaqsYjLx4k/OyJ9JXSq4HdTS9XEzYd70sxaJ/Dg=";
  };

  vendorHash = "sha256-2jv9Uhmkoq5u1kR/bTZp7mVWfKs5EcCf3jNp6ONPmMo=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-TIO3fdUWfc9ZTgCQ7+9X2/fkGjlLelAfgXd5+iofVDQ=";
  };

  vendorHash = "sha256-ysQOO0vh9bzdao70d1QGO9Dh7R9FHYmrTolJ4qjz6mo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # docs/demo is a fake meshStack for the demo recording, not part of the CLI.
  excludedPackages = [ "docs/demo" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/meshcloud/meshstack-cli/cmd/internal.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd meshstack \
      --bash <($out/bin/meshstack completion bash) \
      --fish <($out/bin/meshstack completion fish) \
      --zsh <($out/bin/meshstack completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line interface for meshStack";
    homepage = "https://github.com/meshcloud/meshstack-cli";
    changelog = "https://github.com/meshcloud/meshstack-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      grubmeshi
      henryde
      malhussan
    ];
    mainProgram = "meshstack";
  };
})
