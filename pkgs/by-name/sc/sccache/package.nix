{
  lib,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  rustPlatform,
  pkg-config,
  openssl,
  zstd,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  rustPlatform,
  pkg-config,
  openssl,
  zstd,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  distributed ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.19.0";
=======
<<<<<<< HEAD
  version = "0.19.0";
=======
  version = "0.21.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.21.0";
=======
  version = "0.19.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pname = "sccache";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "sccache";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-iq9/SOS13z8hyt4x03azms+J19jtfYEr7ly4VIENi9s=";
  };

  cargoHash = "sha256-V8WH8QFBpOOP3QV/B+mvqBuSt12VD4sB89gJw86igAE=";

  buildFeatures = lib.optionals distributed [
    "dist-client"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-iq9/SOS13z8hyt4x03azms+J19jtfYEr7ly4VIENi9s=";
  };

  cargoHash = "sha256-V8WH8QFBpOOP3QV/B+mvqBuSt12VD4sB89gJw86igAE=";

  buildFeatures = lib.optionals distributed [
    "dist-client"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "dist-server"
  ];

  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    aws-lc
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    aws-lc
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    openssl
    zstd
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Tests fail because of client server setup which is not possible inside the
  # pure environment, see https://github.com/mozilla/sccache/issues/460
  doCheck = false;

  meta = {
    description = "Ccache with Cloud Storage";
    mainProgram = "sccache";
    homepage = "https://github.com/mozilla/sccache";
    changelog = "https://github.com/mozilla/sccache/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      doronbehar
    ];
    license = lib.licenses.asl20;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeCheckInputs = lib.optionals distributed [
    # The dist-server tests make HTTPS requests
    cacert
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  # Tests fail because of client server setup which is not possible inside the
  # pure environment, see https://github.com/mozilla/sccache/issues/460
  doCheck = false;

  meta = {
    description = "Ccache with Cloud Storage";
    mainProgram = "sccache";
    homepage = "https://github.com/mozilla/sccache";
    changelog = "https://github.com/mozilla/sccache/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      doronbehar
    ];
    license = lib.licenses.asl20;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
