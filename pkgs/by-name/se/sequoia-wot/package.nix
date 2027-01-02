{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitLab,
  fetchpatch,
  aws-lc,
  installShellFiles,
  nix-update-script,
  pkg-config,
  nettle_3,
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

  cargoHash = "sha256-KZvFVrPa0VV6b6HDrRBIXVg6L7upFvAx3kOIZrwKHNg=";

  __structuredAttrs = true;

  cargoPatches = [
    # Add a Cargo feature for the OpenSSL backend
    # https://gitlab.com/sequoia-pgp/sequoia-wot/-/merge_requests/158
    (fetchpatch {
      url = "https://gitlab.com/sequoia-pgp/sequoia-wot/-/commit/2830e2865a63b110a6ec039a93628ca2b788f855.patch";
      hash = "sha256-LgdllxmLIFwSc8uTc7wNggJT+wmI4dTAyF9d3Tn/4j0=";
    })
  ];

  patches = [
    # Update expired test data
    # https://gitlab.com/sequoia-pgp/sequoia-wot/-/merge_requests/159
    (fetchpatch {
      url = "https://gitlab.com/sequoia-pgp/sequoia-wot/-/commit/742de5c16aad24a9da9e4c895d47c9f7bc568908.patch";
      hash = "sha256-q/32u4BtIM9jmmrbJiG9iegdEQ/czhhPpWr2eqtSSB0=";
    })
  ];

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

  buildFeatures = [
    # Upstream uses the sequoia-openpgp crate, which doesn't force you to use a
    # specific crypto backend. As recommended by sequoia-openpgp's crate
    # docs[1], upstream uses `target.'cfg(not(windows))'.dev-dependencies` to
    # choose a different backend when the target platform is Windows or not. We
    # propagate this logic here as well. On non-Windows platforms, we use
    # OpenSSL rather than Nettle, as sequoia-openpgp's Nettle backend does not
    # yet support post-quantum cryptography[2].
    #
    # [1]: https://crates.io/crates/sequoia-openpgp#user-content-intermediate-crate
    # [2]: https://gitlab.com/sequoia-pgp/sequoia/-/blob/openpgp/v2.4.0/openpgp/NEWS#L9-11
    (if stdenv.targetPlatform.isWindows then "sequoia-openpgp/crypto-cng" else "crypto-openssl")
  ];

  doCheck = true;

  nativeCheckInputs = [ gnupg ];

  checkInputs = lib.optionals (!stdenv.targetPlatform.isWindows) [
    # Upstream's tests require the Nettle backend
    nettle_3
  ];

  # Install shell completion files and manual pages. Unfortunately it is hard to
  # predict the paths to all of these files generated during the build, and it
  # is impossible to control these using `$OUT_DIR` or alike, as implied by
  # upstream's `build.rs`. This is a general Rust issue also discussed in
  # https://github.com/rust-lang/cargo/issues/9661, also discussed upstream at:
  # https://gitlab.com/sequoia-pgp/sequoia-wot/-/issues/56
  postInstall = ''
    installShellCompletion --cmd sq-wot \
      --bash target/*/release/build/sequoia-wot-tools/*/out/sq-wot.bash \
      --fish target/*/release/build/sequoia-wot-tools/*/out/sq-wot.fish \
      --zsh  target/*/release/build/sequoia-wot-tools/*/out/_sq-wot
    # Also elv and powershell are generated there
    installManPage \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot.1 \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot-authenticate.1 \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot-lookup.1 \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot-identify.1 \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot-list.1 \
      target/*/release/build/sequoia-wot-tools/*/out/sq-wot-path.1
  '';

  passthru.updateScript = nix-update-script {
    # Skip "post quantum releases", see:
    # - https://github.com/NixOS/nixpkgs/pull/589823
    # - https://gitlab.com/sequoia-pgp/sequoia-sq/-/work_items/605
    # - https://sequoia-pgp.org/blog/2025/11/15/202511-post-quantum-cryptography/
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Rust CLI tool for authenticating bindings and exploring a web of trust";
    homepage = "https://gitlab.com/sequoia-pgp/sequoia-wot";
    changelog = "https://gitlab.com/sequoia-pgp/sequoia-wot/-/blob/${finalAttrs.src.tag}/lib/NEWS";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      doronbehar
      Cryolitia
    ];
    mainProgram = "sq-wot";
  };
})
