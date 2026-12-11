{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  zstd,
  aws-lc,
  sqlite,
  git,
  nix-eval-jobs,
  rom,
  versionCheckHook,
  nix-update-script,
}:
let
  # Use the version of nix that came with nix-eval-jobs per the upstream npb
  # packaging.  This (a) keeps closure sizes down, since it means this package
  # doesn't pull in both Nixpkgs' nix and nix-eval-jobs' nix, (b) removes any
  # risk of incompatibilities between calls to nix inside and outside
  # nix-eval-jobs, and (c) means that -- at time of writing -- we automatically
  # get at least version v2.35 of nix, which npb needs, even though the default
  # Nixpkgs nix version is v2.34.
  inherit (nix-eval-jobs) nix;

  buildCanExecuteHost = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "npb";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.0";
=======
<<<<<<< HEAD
  version = "1.3.0";
=======
  version = "1.3.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.1";
=======
  version = "1.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samestep";
    repo = "npb";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-kZHn1pAF+Z7TGQutLJEBKQPNfQb7JLw5TpYk9PnZvCQ=";
  };

  cargoHash = "sha256-IZHeD3FdYGzhWWGEcvun/nNe8xh5O6hkcyxn5/zR6C0=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-g2pRdFLN3w0SKzTJZ0AKSxdkiBAfH+gbWwoxF+ZomGo=";
  };

  cargoHash = "sha256-kA8jTIRjlAbxvEkdTBnkYt3vQYXc7g70pm/fTaOmDaM=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-kZHn1pAF+Z7TGQutLJEBKQPNfQb7JLw5TpYk9PnZvCQ=";
  };

  cargoHash = "sha256-IZHeD3FdYGzhWWGEcvun/nNe8xh5O6hkcyxn5/zR6C0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [ pkg-config ] ++ lib.optional buildCanExecuteHost installShellFiles;

  buildInputs = [
    aws-lc
    sqlite
    zstd
  ];

  env = {
    GIT_BIN = lib.getExe git;
    NIX_BIN =
      # nix must be at least v2.35, as npb depends on the lazy source copying
      # added in that version.
      assert lib.versionAtLeast nix.version "2.35";
      lib.getExe nix;
    NIX_STORE_BIN = lib.getExe' nix "nix-store";
    NIX_INSTANTIATE_BIN = lib.getExe' nix "nix-instantiate";
    NIX_EVAL_JOBS_BIN = lib.getExe nix-eval-jobs;
    ROM_BIN = lib.getExe rom;
  };

  postInstall = lib.optionalString buildCanExecuteHost ''
    completion_tmp_dir="$(mktemp -d --tmpdir)"
    args=()
    for shell in bash fish zsh; do
        "$out"/bin/npb --completions "$shell" > "$completion_tmp_dir"/"$shell"
        args+=("--$shell" "$completion_tmp_dir"/"$shell")
    done
    installShellCompletion --cmd npb "''${args[@]}"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Nixpkgs build comparison tool";
    longDescription = ''
      A CLI tool to generate reports on the differences in build outcomes
      between a pair of Nixpkgs commits.
    '';
    mainProgram = "npb";
    homepage = "https://github.com/samestep/npb";
    changelog = "https://github.com/samestep/npb/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      samestep
      me-and
    ];
  };
})
