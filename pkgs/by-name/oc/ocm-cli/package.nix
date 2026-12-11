{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "ocm-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.55.0";
=======
<<<<<<< HEAD
  version = "0.55.0";
=======
  version = "0.56.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.56.0";
=======
  version = "0.55.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "open-component-model";
    repo = "ocm";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-PszA853kMuklPRqBkc5Vp7NJFV8ykiJmTU2leqVweQo=";
  };

  vendorHash = "sha256-yVoG2zVYu1PlupEd3tVhGgQcGdi5x+PDKgBNmdpMwiQ=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-7/ATxD7K4+iHwlh1xRvyQbGljJbXauc9Mec2UVV3BLY=";
  };

  vendorHash = "sha256-nTIB/j45M7JfznGb1chHEucYbA7qFtNyBFNATTy5McQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-PszA853kMuklPRqBkc5Vp7NJFV8ykiJmTU2leqVweQo=";
  };

  vendorHash = "sha256-yVoG2zVYu1PlupEd3tVhGgQcGdi5x+PDKgBNmdpMwiQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [
    "cmds/ocm"
    "cmds/cliplugin"
    "cmds/demoplugin"
    "cmds/ecrplugin"
    "cmds/subcmdplugin"
    "cmds/jfrogplugin"
  ];

  nativeBuildInputs = [
    installShellFiles
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/open-component-model/ocm/pkg/version.version=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ocm \
      --bash <($out/bin/ocm completion bash) \
      --zsh <($out/bin/ocm completion zsh) \
      --fish <($out/bin/ocm completion fish)
  '';

  meta = {
    description = "Open Component Model (OCM) is an open standard to describe software bills of delivery (SBOD)";
    longDescription = ''
      OCM is a technology-agnostic and machine-readable format focused on the software artifacts that must be delivered for software products.
      The specification is also used to express metadata needed for security, compliance, and certification purpose.
    '';
    homepage = "https://ocm.software";
    changelog = "https://github.com/open-component-model/ocm/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ h0nIg ];
    mainProgram = "ocm";
    platforms = lib.platforms.unix;
  };
})
