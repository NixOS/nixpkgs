{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  sqlite,
  openssl,
  versionCheckHook,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "arti";
  version = "2.9.0";

  src = fetchFromGitLab {
    domain = "gitlab.torproject.org";
    group = "tpo";
    owner = "core";
    repo = "arti";
    tag = "arti-v${finalAttrs.version}";
    hash = "sha256-mU4GdpMu1qNf29Ntbii0rXDmOSXtETOji7GPvlKAu0Q=";
  };

  # Working around a bug in cargo that appears with cargo-auditable, see
  # https://github.com/rust-secure-code/cargo-auditable/issues/124.
  postPatch = ''
    substituteInPlace crates/arti-relay/Cargo.toml \
      --replace-fail '"dep:opentelemetry-appender-tracing"' '"opentelemetry-appender-tracing"'
    substituteInPlace crates/equix/Cargo.toml \
      --replace-fail '"dep:visibility"' '"visibility"'
    substituteInPlace crates/tor-async-utils/Cargo.toml \
      --replace-fail '"dep:tokio-util"' '"tokio-util"'
    substituteInPlace crates/tor-bin-common/Cargo.toml \
      --replace-fail '"dep:secmem-proc"' '"secmem-proc"'
    substituteInPlace crates/tor-dircommon/Cargo.toml \
      --replace-fail '"dep:http"' '"http"'
    substituteInPlace crates/tor-geoip/Cargo.toml \
      --replace-fail '"dep:derive-deftly"' '"derive-deftly"'
  '';

  buildAndTestSubdir = "crates/arti";
  cargoHash = "sha256-hlB0N4mU5xeIcYjAuScgXMlQ283sr7nLUvmgWBM8Ji0=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ pkg-config ];

  buildInputs = [ sqlite ] ++ lib.optionals stdenv.hostPlatform.isLinux [ openssl ];

  # `full` includes all stable and non-conflicting feature flags. the primary
  # downsides are increased binary size and memory usage for building, but
  # those are acceptable for nixpkgs
  buildFeatures = [ "full" ];
  checkFeatures = [
    "full"
    "experimental-api"
  ];

  # problematic test that hangs the build
  checkFlags = [ "--skip=reload_cfg::test::watch_single_file" ];

  # some of the CLI tests attempt to validate that the filesystem and runtime
  # environment are securely configured, which breaks inside the nix build
  # sandbox. this does NOT affect downstream users of Arti.
  env.ARTI_FS_DISABLE_PERMISSION_CHECKS = 1;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) tor; };
    updateScript = nix-update-script { extraArgs = [ "--version-regex=^arti-v(.*)$" ]; };
  };

  meta = {
    description = "Implementation of Tor in Rust";
    mainProgram = "arti";
    homepage = "https://arti.torproject.org/";
    changelog = "https://gitlab.torproject.org/tpo/core/arti/-/blob/arti-v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      rapiteanu
      whispersofthedawn
    ];
  };
})
