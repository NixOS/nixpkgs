{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  protobuf,
  aws-lc,
  openssl,
  sqlite,
  zlib,
  zstd,
  cacert,
  testers,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cashu-cdk";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.18.7";
=======
<<<<<<< HEAD
  version = "0.18.7";
=======
  version = "0.18.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.18.8";
=======
  version = "0.18.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cashubtc";
    repo = "cdk";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-pdigSS2S0Z1yh5pYzO5+Fgn1xNcA5WKq2hRqENXoroA=";
  };

  cargoHash = "sha256-uYK+KhoDEzZVkleoUvtc17f3QOiLZ1zUkXwDDp3Ga7M=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-E3ERvokZPBQEgaAcTxRQeFufbzjTRpmzFXpJkQIHQzg=";
  };

  cargoHash = "sha256-xHejqrwxCUpOUZJUcZwnkXxwgjj57PA8Oc0/9u//Vc4=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-pdigSS2S0Z1yh5pYzO5+Fgn1xNcA5WKq2hRqENXoroA=";
  };

  cargoHash = "sha256-uYK+KhoDEzZVkleoUvtc17f3QOiLZ1zUkXwDDp3Ga7M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  cargoBuildFlags = [
    "--package=cdk-cli"
    "--package=cdk-mintd"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
    zlib
    zstd
  ];

  nativeCheckInputs = [ cacert ];

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    PROTOC = lib.getExe protobuf;
    PROTOC_INCLUDE = "${protobuf}/include";
  };

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      cdk-cli = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "cdk-cli --version";
      };
      cdk-mintd = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "cdk-mintd --version";
      };
    };
  };

  meta = {
    description = "Cashu wallet CLI and mint daemon";
    homepage = "https://github.com/cashubtc/cdk";
    changelog = "https://github.com/cashubtc/cdk/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ prusnak ];
    mainProgram = "cdk-cli";
  };
})
