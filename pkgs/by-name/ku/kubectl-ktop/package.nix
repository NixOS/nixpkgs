{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "kubectl-ktop";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.7.9";
=======
<<<<<<< HEAD
  version = "0.7.9";
=======
  version = "0.8.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.8.0";
=======
  version = "0.7.9";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "vladimirvivien";
    repo = "ktop";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-owySWr0vXYBGFJlUpQdODfVLo6jcdSQiO73bU926Qmg=";
=======
<<<<<<< HEAD
    hash = "sha256-owySWr0vXYBGFJlUpQdODfVLo6jcdSQiO73bU926Qmg=";
=======
    hash = "sha256-I/YovtEswqjAIWk3X7HS+VUD4N5kjzOa+F2TXY+DZ2c=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-I/YovtEswqjAIWk3X7HS+VUD4N5kjzOa+F2TXY+DZ2c=";
=======
    hash = "sha256-owySWr0vXYBGFJlUpQdODfVLo6jcdSQiO73bU926Qmg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  vendorHash = "sha256-wacVcZi6kJ1LGi4vv+ScZKKNt7qxi4uqNLcQjjyKzIs=";

  excludedPackages = [ ".ci" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/vladimirvivien/ktop/buildinfo.Version=v${finalAttrs.version}"
    "-X github.com/vladimirvivien/ktop/buildinfo.GitSHA=${finalAttrs.src.tag}"
  ];

  postInstall = ''
    ln -s $out/bin/ktop $out/bin/kubectl-ktop
  '';

  doCheck = false;

  meta = {
    description = "Top-like tool for your Kubernetes clusters";
    mainProgram = "kubectl-ktop";
    longDescription = ''
      Following the tradition of Unix/Linux top tools, ktop is a tool that displays useful metrics information about nodes, pods, and other workload resources running in a Kubernetes cluster.
    '';
    homepage = "https://github.com/vladimirvivien/ktop";
    changelog = "https://github.com/vladimirvivien/ktop/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      qjoly
      ivankovnatsky
    ];
  };
})
