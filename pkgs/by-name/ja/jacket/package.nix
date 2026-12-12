{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  llvmPackages_23,
  makeWrapper,
  curl,
  git,
  libffi,
  libxml2,
  ncurses,
  pkg-config,
  sqlite,
  zlib,
  zstd,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jacket";
  version = "0.44.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "matteopolak";
    repo = "jacket";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fsNuhbCCJ39/kH6FhqgTfuaXDypEhx3neEotRNB8VKU=";
  };

  cargoHash = "sha256-k6n8YQMNCR1CJiWtuL3wcca6fXH9T4EAN5DTTXn7ngw=";

  # Cargo's dependency-age policy needs crates.io; dependencies are vendored here.
  postPatch = ''
    rm .cargo/config.toml
  '';

  cargoBuildFlags = [
    "-p"
    "jacket"
    "-p"
    "jaic-cli"
    "-p"
    "jai-language-server"
    "-p"
    "jailint"
  ];

  nativeBuildInputs = [
    llvmPackages_23.llvm.dev
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    llvmPackages_23.llvm
    libffi
    libxml2
    ncurses
    sqlite
    zlib
    zstd
  ];

  env.LLVM_SYS_231_PREFIX = "${llvmPackages_23.llvm.dev}";

  # Integration tests require additional host toolchains and native libraries.
  doCheck = false;

  # cargo-auditable incorrectly passes jaic-cli's mimalloc feature to jailint.
  auditable = false;

  postInstall = ''
    mkdir -p $out/share/jacket
    cp -r stdlib $out/share/jacket/
    find $out/share/jacket/stdlib -type d -name tests -prune -exec rm -rf {} +

    for tool in jacket jaic jailsp jailint; do
      wrapProgram "$out/bin/$tool" \
        --set-default JAIC_STDLIB "$out/share/jacket/stdlib" \
        --set-default JAI_LIBCLANG "${lib.getLib llvmPackages_23.libclang}/lib/libclang${stdenv.hostPlatform.extensions.sharedLibrary}" \
        ${lib.optionalString stdenv.hostPlatform.isDarwin "--set-default JAIC_LINKER ${stdenv.cc}/bin/cc"} \
        --suffix PATH : ${
          lib.makeBinPath (
            [
              stdenv.cc
              stdenv.cc.bintools
              curl
              git
            ]
            ++ lib.optional stdenv.hostPlatform.isDarwin llvmPackages_23.llvm
          )
        }
    done

    # Bootstrap the Jai formatter with the installed compiler.
    export JAIC_CACHE_DIR=$TMPDIR/jaic-cache
    $out/bin/jaic jaifmt/main.jai -O2 -no_debug_info -exe $out/bin/jaifmt
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Unofficial Jai toolchain with a compiler, language server, formatter, linter and project manager";
    homepage = "https://github.com/matteopolak/jacket";
    changelog = "https://github.com/matteopolak/jacket/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      AND [
        agpl3Plus # Compiler and tools
        (OR [
          mit
          asl20
        ]) # Standard library
      ];
    maintainers = [ lib.maintainers.hqnna ];
    mainProgram = "jacket";
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
