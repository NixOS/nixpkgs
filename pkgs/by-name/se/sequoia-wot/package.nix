{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitLab,
  aws-lc,
  installShellFiles,
  nix-update-script,
  pkg-config,
  nettle,
  openssl,
  sqlite,
  gnupg,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sequoia-wot";
  version = "0.15.4";

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-wot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-14OcJHxpNDhd4EPYL2vLShc7FDNTQAihH4VCNP5z32g=";
  };

  cargoHash = "sha256-zdDsl78uxhD3J+xaWTKEEeLduE02elywWJFPYWweVw0=";

  # upstream has no crypto-openssl feature
  cargoPatches = [ ./openssl-backend.patch ];

  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    installShellFiles
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
  ];

  # dev-dependencies force crypto-nettle for tests
  checkInputs = lib.optionals (!stdenv.targetPlatform.isWindows) [
    nettle
  ];

  buildFeatures = [
    # Upstream uses the sequoia-openpgp crate, which doesn't force you to use a
    # specific crypto backend[1]. We use OpenSSL, which unlike Nettle supports
    # post-quantum cryptography (RFC 9980), and CNG on Windows like upstream's
    # `target.'cfg(windows)'.dev-dependencies`.
    #
    # [1]: https://crates.io/crates/sequoia-openpgp#user-content-intermediate-crate
    (
      if stdenv.targetPlatform.isWindows then
        "sequoia-openpgp/crypto-cng"
      else
        "sequoia-openpgp/crypto-openssl"
    )
  ];

  doCheck = true;

  nativeCheckInputs = [ gnupg ];

  # Install shell completion files and manual pages. Unfortunately it is hard to
  # predict the paths to all of these files generated during the build, and it
  # is impossible to control these using `$OUT_DIR` or alike, as implied by
  # upstream's `build.rs`. This is a general Rust issue also discussed in
  # https://github.com/rust-lang/cargo/issues/9661, also discussed upstream at:
  # https://gitlab.com/sequoia-pgp/sequoia-wot/-/issues/56
  postInstall = ''
    installShellCompletion --cmd sq-wot \
      --bash target/*/release/build/sequoia-wot-*/out/sq-wot.bash \
      --fish target/*/release/build/sequoia-wot-*/out/sq-wot.fish \
      --zsh  target/*/release/build/sequoia-wot-*/out/_sq-wot
    # Also elv and powershell are generated there
    installManPage \
      target/*/release/build/sequoia-wot-*/out/sq-wot.1 \
      target/*/release/build/sequoia-wot-*/out/sq-wot-authenticate.1 \
      target/*/release/build/sequoia-wot-*/out/sq-wot-lookup.1 \
      target/*/release/build/sequoia-wot-*/out/sq-wot-identify.1 \
      target/*/release/build/sequoia-wot-*/out/sq-wot-list.1 \
      target/*/release/build/sequoia-wot-*/out/sq-wot-path.1
  '';

  passthru.updateScript = nix-update-script {
    # skip -pqc pre-release tags
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Rust CLI tool for authenticating bindings and exploring a web of trust";
    homepage = "https://gitlab.com/sequoia-pgp/sequoia-wot";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      doronbehar
      Cryolitia
    ];
    mainProgram = "sq-wot";
  };
})
