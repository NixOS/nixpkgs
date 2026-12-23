{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installAgentSkills,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
  aws-lc,
  leptonica,
  libheif,
  onnxruntime,
  sqlite,
  tesseract,
  zlib,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xberg-cli";
  version = "1.5.5";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "xberg-io";
    repo = "xberg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7EBNyQ37XCl0P0nPpRnL2vsoCKjDZCOj64dJ7iGFJxQ=";
  };

  cargoHash = "sha256-IrMgh3uLDFqxj2TOv5nnhV38LDSBzs7i/DJIAxirUFQ=";

  cargoBuildFlags = [ "--package=xberg-cli" ];
  # Integration tests need the test_documents submodule
  cargoTestFlags = [
    "--package=xberg-cli"
    "--bins"
  ];

  # Upstream's release feature set, linking system Tesseract
  buildFeatures = [
    "api"
    "mcp"
    "mcp-http"
    "heic"
    "ort-dynamic"
    "xberg/tesseract-dynamic"
  ];

  # libz-sys links the shared zlib
  postPatch = ''
    substituteInPlace crates/xberg-libwpd/build.rs \
      --replace-fail 'rustc-link-lib=static=z' 'rustc-link-lib=z'
  '';

  nativeBuildInputs = [
    pkg-config
    installAgentSkills
    installShellFiles
  ];

  buildInputs = [
    aws-lc
    leptonica
    libheif
    sqlite
    # xberg downloads checksum-pinned tessdata at runtime
    (tesseract.override { enableLanguages = [ ]; })
    zlib
    zstd
  ];

  env = {
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    # Tree-sitter grammars are downloaded at runtime
    TSLP_OFFLINE = "1";
  };

  checkFlags = [
    # Races: checks each worker's addresses before the other workers have exited
    "--skip=large_blocks::tests::mapped_buffers_released_on_other_threads_leave_no_entries"
  ];

  # An empty RUST_LOG from buildRustPackage disables the CLI's default log level
  preCheck = ''
    unset RUST_LOG
  '';

  # The tree also contains development skills and per-agent copies
  dontInstallAgentSkills = true;

  # ort-dynamic loads ONNX Runtime from $out/lib
  postInstall = ''
    mkdir -p $out/lib
    ln -s ${lib.getLib onnxruntime}/lib/libonnxruntime${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/

    for skill in skills/*/; do
      installSkill "$skill"
    done
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd xberg \
      --bash <($out/bin/xberg completions bash) \
      --fish <($out/bin/xberg completions fish) \
      --zsh <($out/bin/xberg completions zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Extract text, tables, metadata and images from documents";
    homepage = "https://xberg.io";
    changelog = "https://github.com/xberg-io/xberg/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Shrub24 ];
    mainProgram = "xberg";
    platforms = lib.platforms.unix;
  };
})
