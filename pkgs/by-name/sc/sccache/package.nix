{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  rustPlatform,
  aws-lc,
  pkg-config,
  openssl,
  zstd,
  cacert,
  versionCheckHook,
  nix-update-script,
  # Also build the sccache-dist server; distributed client support is always built
  distributed ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  version = "0.21.0";
  pname = "sccache";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "sccache";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WkR7oVSVpr2RAiRULr0EEHZwb4zuZEvNVJthgxThmoI=";
  };

  cargoHash = "sha256-sFEYobNmhdfTQt+uXHQQx4RnQmmc0nB2bJToqauV1es=";

  __structuredAttrs = true;

  patches = [
    # Let tests find the incremental session under cargoCheckHook's build target
    # https://github.com/mozilla/sccache/pull/3111
    (fetchpatch {
      name = "tests-search-incremental-session.patch";
      url = "https://github.com/mozilla/sccache/commit/810d3c10b24f01947c3e3d9df7513f8b20cc8835.patch";
      hash = "sha256-6EIYuDowFuOYKQcCGMDhzXlAp/+2D1VF3Bwhv5kpOFM=";
    })
    # Let tests run without /usr/bin/env in the build sandbox
    # https://github.com/mozilla/sccache/pull/3112
    (fetchpatch {
      name = "tests-no-usr-bin-env.patch";
      url = "https://github.com/mozilla/sccache/commit/e32db5d5251a0a1a2199a2860f31dabcdad0e7ac.patch";
      hash = "sha256-EC+Dg4q6kTkg4lm8ohWowupLN6Mi9Zq2lVCLget6Vqg=";
    })
    # Let tests build their test crate without network access
    # https://github.com/mozilla/sccache/pull/3113
    (fetchpatch {
      name = "tests-vendor-itoa.patch";
      url = "https://github.com/mozilla/sccache/commit/76bb7771c6dc0c159ad886603636a7a33b9f810b.patch";
      hash = "sha256-1OZOlsu0TLYYp5HArYiWMtLbYTaGbMNm7Tw+wbsn7is=";
    })
  ];

  buildFeatures = lib.optionals distributed [
    "dist-server"
  ];

  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  nativeCheckInputs = lib.optionals distributed [
    # The dist-server tests make HTTPS requests
    cacert
  ];

  checkFlags = [
    "--exact"
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    # ldd failed on a non-ET_EXEC elf
    "--skip=compiler::rust::test_toolchain_package_through_symlinked_libdir"
  ];

  cargoTestFlags = [
    "--no-fail-fast"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compilation cache with local and cloud storage backends";
    mainProgram = "sccache";
    homepage = "https://github.com/mozilla/sccache";
    changelog = "https://github.com/mozilla/sccache/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [
      doronbehar
      anish
    ];
    license = lib.licenses.asl20;
  }
  // lib.optionalAttrs distributed {
    # sccache-dist only builds on these platforms
    # https://github.com/mozilla/sccache/blob/v0.21.0/src/bin/sccache-dist/main.rs#L38-L53
    platforms =
      lib.intersectLists lib.platforms.linux (lib.platforms.x86_64 ++ lib.platforms.aarch64)
      ++ lib.platforms.freebsd;
  };
})
