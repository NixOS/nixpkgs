{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  protobuf,

  # nativeBuildInputs
  cmake,
  darwin,
  perl,
  pkg-config,

  # buildInputs
  aws-lc,
  openssl,
  rdkafka,
  rust-jemalloc-sys-unprefixed,
  zlib,
  zstd,

  # tests
  cacert,
  versionCheckHook,

  # passthru
  testers,
  restate,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "restate";
  version = "1.8.1";

  src = fetchFromGitHub {
    owner = "restatedev";
    repo = "restate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YcBj96am1K4S7xvlMMMMy6FRXRjHqtD/F3TPLeiBqK4=";
  };

  cargoHash = "sha256-vE91IfxBA5PtoGAijzslpYrg5+MHR+mK4rm+e/3Grkw=";

  __structuredAttrs = true;

  env = {
    PROTOC = lib.getExe protobuf;
    PROTOC_INCLUDE = "${protobuf}/include";

    VERGEN_GIT_SHA = "v${finalAttrs.version}";

    # rustflags as defined in the upstream's .cargo/config.toml
    RUSTFLAGS =
      let
        target = stdenv.hostPlatform.config;
        targetFlags = lib.fix (self: {
          build = [
            "-C force-unwind-tables"
            "--cfg uuid_unstable"
            "--cfg tokio_unstable"
          ];

          "aarch64-unknown-linux-gnu" = self.build ++ [
            # Enable frame pointers to support Parca (https://github.com/parca-dev/parca-agent/pull/1805)
            "-C force-frame-pointers=yes"
            "--cfg tokio_taskdump"
          ];

          "x86_64-unknown-linux-musl" = self.build ++ [
            "-C link-self-contained=yes"
            "--cfg tokio_taskdump"
          ];

          "aarch64-unknown-linux-musl" = self.build ++ [
            # Enable frame pointers to support Parca (https://github.com/parca-dev/parca-agent/pull/1805)
            "-C force-frame-pointers=yes"
            "-C link-self-contained=yes"
            "--cfg tokio_taskdump"
          ];
        });
      in
      lib.concatStringsSep " " (lib.attrsets.attrByPath [ target ] targetFlags.build targetFlags);

    # Have to be set to dynamically link librdkafka
    CARGO_FEATURE_DYNAMIC_LINKING = 1;

    NIX_CFLAGS_COMPILE = toString (
      # tikv-jemalloc-sys has a strerror_r return type mismatch (-Wint-conversion)
      [ "-Wno-error=int-conversion" ]
      # krb5-src contains K&R-style C code incompatible with GCC's default C23 standard,
      # and glibc's const-preserving strchr trips its -Werror=discarded-qualifiers.
      # Clang already defaults to gnu17 and rejects -std=gnu17 for C++ sources.
      ++ lib.optionals stdenv.cc.isGNU [
        "-std=gnu17"
        "-Wno-error=discarded-qualifiers"
      ]
    );
  };

  nativeBuildInputs = [
    cmake
    perl
    pkg-config
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # krb5-src needs mig to generate its KCM RPC stubs
    darwin.bootstrap_cmds
  ];

  buildInputs = [
    aws-lc
    openssl
    rdkafka
    # tikv-jemalloc-sys's vendored jemalloc configure breaks under gcc 15.
    rust-jemalloc-sys-unprefixed
    zlib
    zstd
  ];

  nativeCheckInputs = [
    cacert
  ];

  useNextest = true;
  # Feature resolution seems to be failing due to this https://github.com/rust-lang/cargo/issues/7754
  auditable = false;

  checkFlags = [
    # Error: deadline has elapsed
    "--skip"
    "replicated_loglet"
    # TIMEOUT [ 180.006s]
    "--skip"
    "fast_forward_over_trim_gap"
    # TIMEOUT (could be related to https://github.com/restatedev/restate/issues/3043)
    "--skip"
    "restatectl_smoke_test"
  ];

  __darwinAllowLocalNetworking = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    tests.restateCliVersion = testers.testVersion {
      package = restate;
      command = "restate --version";
    };
    tests.restateServerVersion = testers.testVersion {
      package = restate;
      command = "restate-server --version";
    };
    tests.restateCtlVersion = testers.testVersion {
      package = restate;
      command = "restatectl --version";
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Platform for developing distributed fault-tolerant applications";
    homepage = "https://restate.dev";
    changelog = "https://github.com/restatedev/restate/releases/tag/v${finalAttrs.version}";
    mainProgram = "restate";
    license = lib.licenses.bsl11;
    maintainers = with lib.maintainers; [ myypo ];
  };
})
