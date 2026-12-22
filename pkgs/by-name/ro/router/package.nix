{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  pkg-config,
  protobuf,
  elfutils,
  rust-jemalloc-sys,
  zstd,
  cacert,
  libredirect,
  nix-update-script,
  testers,
  router,
}:

rustPlatform.buildRustPackage rec {
  pname = "router";
  version = "1.56.0";

  src = fetchFromGitHub {
    owner = "apollographql";
    repo = "router";
    rev = "v${version}";
    hash = "sha256-4l9nTbtF8hy2x1fdRhmMKcYxTD6wWKXIfihLTWdtm7U=";
  };

  cargoHash = "sha256-1AKYOv7kT60H8x1qmtPqR4Wxq1DxSCDzt+Uv7MRUeaw=";

  nativeBuildInputs = [
    cmake
    pkg-config
    protobuf
  ];

  buildInputs = [
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    rust-jemalloc-sys
  ];

  checkInputs = lib.optionals stdenv.hostPlatform.isLinux [
    elfutils
  ];

  nativeCheckInputs = [
    cacert
    libredirect.hook
  ];

  # The v8 package will try to download a `librusty_v8.a` release at build time to our read-only filesystem
  # To avoid this we pre-download the file and export it via RUSTY_V8_ARCHIVE
  env.RUSTY_V8_ARCHIVE = callPackage ./librusty_v8.nix { };

  # Creating the router's HTTP client fails without /etc/resolv.conf, which the
  # sandbox does not provide.
  preCheck = ''
    echo "nameserver 127.0.0.1" > resolv.conf
    export NIX_REDIRECTS="/etc/resolv.conf=$(realpath resolv.conf)"

    # buildRustPackage sets this to an empty string, which overrides the log
    # filters under test.
    unset RUST_LOG
  '';

  __darwinAllowLocalNetworking = true;

  # The system-configuration crate panics with "Attempted to create a NULL
  # object." when the sandbox blocks its connection to configd.
  sandboxProfile = ''
    (allow mach-lookup (global-name "com.apple.SystemConfiguration.configd"))
  '';

  # Upstream uses nextest. With cargo test, apollo_metrics_enabled sometimes
  # hangs.
  useNextest = true;

  # Exclude apollo-router's integration tests, as many need internet access or
  # services such as Redis.
  cargoTestFlags = [
    "--lib"
    "--test=main" # apollo-federation's integration tests
  ];

  # nextest does not accept the --skip=<name> form.
  checkFlags = [
    "--skip"
    "query_planner::tests::missing_typename_and_fragments_in_requires"
    # These query Apollo's demo subgraphs.
    "--skip"
    "router::tests::basic_event_stream_test"
    "--skip"
    "router::tests::schema_update_test"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion { package = router; };
  };

  meta = {
    description = "Configurable, high-performance routing runtime for Apollo Federation";
    homepage = "https://www.apollographql.com/docs/router/";
    license = lib.licenses.elastic20;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    maintainers = [ lib.maintainers.bbigras ];
  };
}
