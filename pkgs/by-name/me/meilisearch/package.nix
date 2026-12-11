{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nixosTests,
  nix-update-script,
  oniguruma,
  pkg-config,
  rust-jemalloc-sys-unprefixed,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "meilisearch";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.59.0";
=======
<<<<<<< HEAD
  version = "1.59.0";
=======
  version = "1.60.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.60.1";
=======
  version = "1.59.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "meilisearch";
    repo = "meilisearch";
    tag = "v${finalAttrs.version}";

    # Store Git commit information used by the build script that won't be
    # available once the .git directory is deleted.
    forceFetchGit = true;
    postCheckout = ''
      (
          cd "$out"
          hash="$(git rev-parse HEAD)"
          message="$(git log -1 --pretty=format:%B)"
          timestamp="$(git log -1 --pretty=format:%cI)"
          describe="$(git describe --always --tags)"
          printf 'declare -x %s=%q\n' \
                  VERGEN_GIT_SHA "$hash" \
                  VERGEN_GIT_COMMIT_MESSAGE "$message" \
                  VERGEN_GIT_COMMIT_TIMESTAMP "$timestamp" \
                  VERGEN_GIT_DESCRIBE "$describe" |
              tee build-env
      )
    '';

<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-CO3qdkYIhgmLkEz23i+Teh9kixCT3IJZHgNLsgX0Wj4=";
=======
<<<<<<< HEAD
    hash = "sha256-CO3qdkYIhgmLkEz23i+Teh9kixCT3IJZHgNLsgX0Wj4=";
=======
    hash = "sha256-x86TZbyLVEuXJD4IbT5vOHToeXiWz2Rk5slwBpawrG8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-x86TZbyLVEuXJD4IbT5vOHToeXiWz2Rk5slwBpawrG8=";
=======
    hash = "sha256-CO3qdkYIhgmLkEz23i+Teh9kixCT3IJZHgNLsgX0Wj4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoBuildFlags = [ "--package=meilisearch" ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-FSZp3oHZv4JFN/qTEjlY1OXJnHJOtxRXLeEydSWRvHw=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-FSZp3oHZv4JFN/qTEjlY1OXJnHJOtxRXLeEydSWRvHw=";
=======
  cargoHash = "sha256-gIpi7JAo+gvbvPvbF/w34UDi1MP8NXhxSk+WwvWv1pE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-gIpi7JAo+gvbvPvbF/w34UDi1MP8NXhxSk+WwvWv1pE=";
=======
  cargoHash = "sha256-FSZp3oHZv4JFN/qTEjlY1OXJnHJOtxRXLeEydSWRvHw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # Default features include mini dashboard which downloads something from the internet.
  buildNoDefaultFeatures = true;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    oniguruma
    rust-jemalloc-sys-unprefixed
  ];

  # Pick up environment variables stored when fetching the git package, then
  # delete the file for a clean build environment.
  preBuild = ''
    source build-env
    rm build-env
  '';

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };
    tests = {
      meilisearch = nixosTests.meilisearch;
    };
  };

  # Tests will try to compile with mini-dashboard features which downloads something from the internet.
  doCheck = false;

  meta = {
    description = "Powerful, fast, and an easy to use search engine";
    mainProgram = "meilisearch";
    homepage = "https://docs.meilisearch.com/";
    changelog = "https://github.com/meilisearch/meilisearch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      happysalada
      bbenno
    ];
    platforms = [
      "aarch64-linux"
      "aarch64-darwin"
      "riscv64-linux"
      "x86_64-linux"
    ];
  };
})
