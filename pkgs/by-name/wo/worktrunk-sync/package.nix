{
  lib,
  fetchFromGitHub,
  gitMinimal,
  makeWrapper,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "worktrunk-sync";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.3.1";
=======
<<<<<<< HEAD
  version = "0.3.1";
=======
  version = "0.6.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.6.1";
=======
  version = "0.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "pablospe";
    repo = "worktrunk-sync";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-WrSFpUHLjl6rJa3f0cNxlGC/Im0NZD1/uxeuiZrrqMs=";
  };

  cargoHash = "sha256-oYmZl1upgFeUKSHSBX0j+bYQ1cSZGtmGFc/k6a5ruVE=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-9EOC0nwohFdPQLjCMVl/Aq7yGo7FMJJFtxJLq7jcJxw=";
  };

  cargoHash = "sha256-9v+96wIsldpvr/KRvRy2dTPIiQVvuXsXNhvOIsy//eE=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-WrSFpUHLjl6rJa3f0cNxlGC/Im0NZD1/uxeuiZrrqMs=";
  };

  cargoHash = "sha256-oYmZl1upgFeUKSHSBX0j+bYQ1cSZGtmGFc/k6a5ruVE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [ makeWrapper ];

  nativeCheckInputs = [ gitMinimal ];

  postInstall = ''
    wrapProgram $out/bin/wt-sync \
      --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rebase stacked worktree branches in dependency order";
    homepage = "https://github.com/pablospe/worktrunk-sync";
    changelog = "https://github.com/pablospe/worktrunk-sync/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ steveej ];
    mainProgram = "wt-sync";
  };
})
