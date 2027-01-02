{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  coreutils,
  installShellFiles,
  makeWrapper,
  pkg-config,
  zstd,
  cacert,
  clippy,
  git,
  writableTmpDirAsHomeHook,
  writeShellScriptBin,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mbx";
  version = "2.0.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "mr-boxington";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jFmQPFu2IfoKdbLC5dVECR91ugOwdjT8paHVP25OC9I=";
  };

  cargoHash = "sha256-ApV3RAOpWsVow3zbEgwZwrp1l0A/yio9NB8ciuri6CE=";

  postPatch = ''
    substituteInPlace crates/mbx/src/target_lease_tests.rs \
      --replace-fail '["/bin/sleep", "/usr/bin/sleep"]' '["${lib.getExe' coreutils "sleep"}"]'
  '';

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  cargoBuildFlags = [
    "--package"
    "mbx"
  ];

  nativeCheckInputs = [
    cacert
    clippy
    git
    writableTmpDirAsHomeHook
  ];

  # The integration tests build small test crates with cargo and check the results. Those
  # builds inherit settings from the Nix rust hooks that end up breaking the tests' expectations:
  # - CARGO_BUILD_TARGET puts output in target/<triple>/, but the tests look in target/debug/.
  # - With a custom linker, mbx does not cache the link step, but the tests expect it cached.
  #   The linker is set both in the .cargo/config.toml written by cargoSetupHook and by
  #   CARGO_TARGET_<host>_LINKER.
  # To work around this, we wrap cargo so as to have it ignore these.
  preCheck = ''
    sed -i '/"linker" = /d' "$NIX_BUILD_TOP/.cargo/config.toml"
    export PATH=${writeShellScriptBin "cargo" ''
      unset CARGO_BUILD_TARGET CARGO_TARGET_${stdenv.hostPlatform.rust.cargoEnvVarTarget}_LINKER
      exec ${lib.getExe' rustPlatform.rust.cargo "cargo"} "$@"
    ''}/bin:$PATH
  '';

  cargoTestFlags = [
    "--package"
    "mbx"
  ];

  checkFlags = [
    # Require rust-lld; rustup ships this, but nixpkgs intentionally does not,
    # using plain lld instead
    "--skip=managed_linker::tests::rust_lld_repairs_a_dangling_cached_shim"
    "--skip=rejects_nested_managed_linker_storage"
    # Requires CA certs, but also clears the environment, meaning NIX_SSL_CERT_FILE is ignored.
    # As that is how the cert is passed instead of the regular /etc/ssl,
    # the test can't find the certs it needs.
    "--skip=doctor_json_distinguishes_s3_throttling_from_other_failures"
  ];

  # A `cargo` shim that runs every cargo command through mbx.
  # This is in libexec, such as to not shadow cargo by default.
  # If a user wants to shadow cargo, they can add `${pkgs.mbx.cargoShimDir}`
  # to their `$PATH`.
  postInstall = ''
    makeWrapper "$out/bin/mbx" "$out/libexec/mbx/cargo" \
      --set MBX_CARGO_SHIM_MODE 1 \
      --set MBX_CARGO_SHIM_PATH "$out/libexec/mbx/cargo"
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd mbx \
      --bash <("$out/bin/mbx" completion bash) \
      --fish <("$out/bin/mbx" completion fish) \
      --zsh <("$out/bin/mbx" completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.cargoShimDir = "${finalAttrs.finalPackage}/libexec/mbx";

  meta = {
    description = "Build cache for Rust projects";
    homepage = "https://mr-boxington.jdx.dev";
    changelog = "https://github.com/jdx/mr-boxington/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kilyanni ];
    mainProgram = "mbx";
  };
})
