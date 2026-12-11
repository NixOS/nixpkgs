{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "ketch";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.21.0";
=======
<<<<<<< HEAD
  version = "0.21.0";
=======
  version = "0.22.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.22.0";
=======
  version = "0.21.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "1broseidon";
    repo = "ketch";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-+jPPb9/BKhWm8ABecOOdF8k1Y6JC6LbYvRkHSn5tzWg=";
=======
<<<<<<< HEAD
    hash = "sha256-+jPPb9/BKhWm8ABecOOdF8k1Y6JC6LbYvRkHSn5tzWg=";
=======
    hash = "sha256-zHjqaatsaItIkgtwh6sqlEJ7oAWbLQrbgJetL8M+h1k=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-zHjqaatsaItIkgtwh6sqlEJ7oAWbLQrbgJetL8M+h1k=";
=======
    hash = "sha256-+jPPb9/BKhWm8ABecOOdF8k1Y6JC6LbYvRkHSn5tzWg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  vendorHash = "sha256-ixmodeSZIWoJXLP2XvyktYpGgVEpeWLnSd4/kT+s+iw=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/1broseidon/ketch/cmd.version=${finalAttrs.version}"
  ];

  # fixes failing test https://github.com/1broseidon/ketch/blob/3722f58c1ff5c6b14b687ca3f925587996033536/cmd/config_golden_test.go#L33
  # precedent: https://github.com/NixOS/nixpkgs/blob/bbc4e5521d1a4c19312d0ada5ac3e5c214ea0fa0/pkgs/by-name/gr/grype/package.nix#L80
  preCheck = ''
    unset ldflags
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, stateless CLI for web search and scrape. Built for AI agents.";
    homepage = "https://chain.sh/ketch/";
    changelog = "https://github.com/1broseidon/ketch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      stephsi
    ];
    mainProgram = "ketch";
  };
})
