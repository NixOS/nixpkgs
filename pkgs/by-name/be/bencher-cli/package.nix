{
  lib,
  fetchFromGitHub,
  rustPlatform,
  mold,
  pkg-config,
  aws-lc,
  sqlite,
  nix-update-script,
  versionCheckHook,
  rustc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bencher-cli";
  version = "0.6.23";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "bencherdev";
    repo = "bencher";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vM3qQJ6jJdWNrXyaOT3AnyFD4FRFIUbhDYuHzPL1zEw=";
  };

  cargoHash = "sha256-KFFe48gjoGSot6FBfNpnAUNZAhOsOpAufGoOT/fV23Q=";

  nativeBuildInputs = [
    pkg-config
    mold
  ];

  buildInputs = [
    aws-lc
  ];

  checkInputs = [ sqlite ];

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
    # The originals are restored for the tests
    find . -path '*/plus/*' -type f ! -name Cargo.toml -print0 > ../plus-files
    tar --create --file=../plus.tar --null --files-from=../plus-files
    xargs -0 truncate -s 0 < ../plus-files

    # Avoid enabling "plus" on the CLI's crates in tests
    substituteInPlace Cargo.toml \
      --replace-fail \
        'bencher_api_tests = { path = "lib/bencher_api_tests" }' \
        'bencher_api_tests = { path = "lib/bencher_api_tests", default-features = false }'
  '';

  preCheck = lib.optionalString finalAttrs.buildNoDefaultFeatures ''
    tar --extract --touch --file=../plus.tar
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
      The Nix derivation does not distribute the proprietary features.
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
