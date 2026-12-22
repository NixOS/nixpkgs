{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  cacert,
  zstd,
  xz,
  cargo,
  rustc,
  llvmPackages,
  squashfsTools,
  jdk17,
  kotlin,
  gradle ? null,
  withGradle ? false,
  android-tools ? null,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "crorust";
  version = "0.0.3";

  src = fetchFromGitHub {
    owner = "adi1ahmad";
    repo = "crorust";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CcaLf15SN1qnmxet2x2LPXzg77OuAE0PH3dAZMjQ8js=";
  };

  cargoHash = "sha256-porLgZoppvALB74n5MMjY7rJnuDXvm1vk74MFRprcEo=";

  # Upstream .cargo/config.toml hardcodes target-dir = ".cache/target" and -fuse-ld=lld,
  # which conflicts with Nixpkgs' stdenv linker and cargo-install-hook.
  postPatch = ''
    rm -f .cargo/config.toml
  '';

  cargoBuildFlags = [
    "-p"
    "crorust"
  ];

  # Explicitly test all 8 workspace crates (do NOT omit cargoTestFlags, because nixpkgs
  # cargoCheckHook otherwise inherits cargoBuildFlags = [ "-p" "crorust" ]).
  cargoTestFlags = [ "--workspace" ];

  # Avoid Linux ETXTBSY ("Text file busy") race when crorust-runtime-stub integration tests
  # fork-exec freshly written binaries concurrently across threads.
  dontUseCargoParallelTests = true;

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  nativeCheckInputs = [
    cacert
  ]
  ++ lib.optional (
    android-tools != null && lib.meta.availableOn stdenv.hostPlatform android-tools
  ) android-tools;

  preCheck = ''
    export HOME=$TMPDIR
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
  '';

  buildInputs = [
    zstd
    xz
  ];

  postInstall = ''
    wrapProgram $out/bin/crorust \
      --suffix PATH : ${
        lib.makeBinPath (
          [
            cargo
            rustc
            llvmPackages.clang
            llvmPackages.lld
            llvmPackages.llvm
            jdk17
            kotlin
          ]
          ++ lib.optional (
            android-tools != null && lib.meta.availableOn stdenv.hostPlatform android-tools
          ) android-tools
          ++ lib.optional (withGradle && gradle != null) gradle
          ++ lib.optional (!stdenv.hostPlatform.isDarwin) squashfsTools
        )
      } \
      --set-default JAVA_HOME ${jdk17.home}
  '';

  meta = {
    description = "Cross-platform build, packaging and signing tool for Rust desktop and mobile apps";
    homepage = "https://crorust.com";
    changelog = "https://github.com/adi1ahmad/crorust/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "crorust";
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.adi1ahmad ];
  };
})
