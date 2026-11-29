{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  zstd,
  stdenv,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bigsift";
  version = "0.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "kernelstub";
    repo = "bigsift";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nDBEIUZ4zlyOaYc7RHXKw51fmzEzD9Z2MPV4DLjvS0I=";
  };

  cargoHash = "sha256-qJjeZEgykk2nV+Ma1vUNr0CkhAuMW1CAc7o+C9kRGsk=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ zstd ];
  env.ZSTD_SYS_USE_PKG_CONFIG = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd bigsift \
      --bash <($out/bin/bigsift --generate-completions bash) \
      --zsh <($out/bin/bigsift --generate-completions zsh) \
      --fish <($out/bin/bigsift --generate-completions fish)
    $out/bin/bigsift --generate-man > bigsift.1
    installManPage bigsift.1
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Parallel, memory-efficient grep built for very large files";
    longDescription = ''
      bigsift is a grep-like search tool that splits large files into
      line-aligned chunks and searches them on every CPU core at once while
      keeping output in file order. It supports regexes, literal and
      multi-literal (Aho-Corasick) search, hex byte patterns with wildcards,
      a byte mode for files without line breaks, context lines, JSON output,
      gzip/zstd input and gitignore-aware directory search.
    '';
    homepage = "https://github.com/kernelstub/bigsift";
    changelog = "https://github.com/kernelstub/bigsift/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kernelstub ];
    mainProgram = "bigsift";
    platforms = lib.platforms.unix;
  };
})
