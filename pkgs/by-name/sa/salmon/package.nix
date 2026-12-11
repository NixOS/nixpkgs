{
  lib,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  rustPlatform,
  xz,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "salmon";
  version = "2.13.0";

  src = fetchFromGitHub {
    owner = "COMBINE-lab";
    repo = "salmon";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r9zYVhJl3eGE5fP0z4izDXpw8rFxOEbzxi8gq/wGbQM=";
  };

  cargoHash = "sha256-8z7P84LWwQDBwNGFC3zJr8ARR8vSWuvb31AV2nrfg70=";

  # buildRustPackage exports RUST_LOG="" by default; that silences the CLI's
  # tracing output, which salmon-cli tests assert on. "info" matches the
  # binary's own default filter.
  logLevel = "info";

  # liblzma-sys (via xz2) and zstd-sys link the system libraries via pkg-config
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    xz
    zstd
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool for quantifying the expression of transcripts using RNA-seq data";
    mainProgram = "salmon";
    longDescription = ''
      Salmon is a tool for quantifying the expression of transcripts
      using RNA-seq data. It couples selective alignment with a
      two-phase inference procedure to provide accurate expression
      estimates very quickly and while using little memory. Salmon
      accounts for experimental attributes and biases commonly
      observed in real RNA-seq data. The 2.x line is a from-scratch
      Rust reimplementation of the original C++ salmon: outputs keep
      the same formats, but indices built with salmon 1.x must be
      rebuilt.
    '';
    homepage = "https://combine-lab.github.io/salmon";
    changelog = "https://github.com/COMBINE-lab/salmon/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.mimame ];
  };
})
