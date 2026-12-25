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
  version = "1.60.2";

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

    hash = "sha256-L87KBeHIuEfISgZuZvsb6nVg6NQdib12b8vQpVn3U+I=";
  };

  cargoBuildFlags = [ "--package=meilisearch" ];

  cargoHash = "sha256-iHWUhjV/0GYNQEyX6Jtr5ekKYrEYgVdz36dPSqxmDuY=";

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
      debtquity
    ];
    platforms = [
      "aarch64-linux"
      "aarch64-darwin"
      "riscv64-linux"
      "x86_64-linux"
    ];
  };
})
