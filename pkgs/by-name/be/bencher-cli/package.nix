{
  lib,
  fetchFromGitHub,
  rustPlatform,
  mold,
  pkg-config,
  aws-lc,
  nix-update-script,
  versionCheckHook,
  rustc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bencher-cli";
  version = "0.6.19";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "bencherdev";
    repo = "bencher";
    rev = "v${finalAttrs.version}";
    hash = "sha256-BpqTP4NBj9U2Sn50C7P3fVnZsAk16Vv0zp2jJrPQ/1I=";
  };

  cargoHash = "sha256-BnBT+XWRseltUhWW8kzwfzUPIM/VbPx1FQ7y7Rezz4o=";

  nativeBuildInputs = [
    pkg-config
    mold
  ];

  buildInputs = [
    aws-lc
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  cargoBuildFlags = [ "--package=bencher_cli" ];
  cargoTestFlags = [ "--package=bencher_cli" ];
  # Build the open-source version
  buildNoDefaultFeatures = true;
  checkNoDefaultFeatures = finalAttrs.buildNoDefaultFeatures;

  postPatch = lib.optionalString finalAttrs.buildNoDefaultFeatures ''
    # Replaces the proprietary Rust files with empty files
    # This is just a safeguard, the build shouldn't touch these files anyways
    echo "find . -path '*/plus/*' -type f ! -name Cargo.toml -exec truncate -s 0 {} +"
    find . -path '*/plus/*' -type f ! -name Cargo.toml -exec truncate -s 0 {} +

    # The CLI's integration tests only exist with the "plus" feature, but their
    # dev-dependency, bencher_api_tests, enables "plus" by default
    substituteInPlace services/cli/Cargo.toml \
      --replace-fail 'bencher_api_tests.workspace = true' ""
    substituteInPlace services/cli/src/lib.rs \
      --replace-fail $'#[cfg(test)]\nuse bencher_api_tests as _;' ""
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-Line interface for the Bencher continuous benchmarking platform";
    mainProgram = "bencher";
    longDescription = ''
      Bencher is a suite of continuous benchmarking tools.
      Bencher allows you to detect and prevent performance regressions
      *before* they hit production.

      - Run: Run your benchmarks locally or in CI using your favorite
        benchmarking tools. The bencher CLI simply wraps your existing
        benchmark harness and stores its results.
      - Track: Track the results of your benchmarks over time. Monitor, query,
        and graph the results using the Bencher web console based on the source
        branch, testbed, benchmark, and measure.
      - Catch: Catch performance regressions in CI. Bencher uses state of the
        art, customizable analytics to detect performance regressions before
        they make it to production.

      Bencher's source repo includes non-free features, included in the build
      as the Cargo feature "plus".
      Files in the plus directories are proprietary, while the other files
      are dual Apache-2.0/MIT licensed.
      The Nix derivation does not compile the proprietary features.
    '';
    homepage = "https://bencher.dev";
    changelog = "https://github.com/bencherdev/bencher/releases/tag/v${finalAttrs.version}";
    license =
      if finalAttrs.buildNoDefaultFeatures then
        lib.licenses.OR [
          lib.licenses.asl20
          lib.licenses.mit
        ]
      else
        lib.licenses.unfree;
    platforms = rustc.meta.platforms;
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
