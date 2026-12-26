{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  # buildInputs
  aws-lc,
  rust-jemalloc-sys,
  zstd,

  # nativeBuildInputs
  installShellFiles,
  makeBinaryWrapper,
  pkg-config,

  buildPackages,
  versionCheckHook,
  python3Packages,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uv";
  version = "0.14.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "astral-sh";
    repo = "uv";
    tag = finalAttrs.version;
    hash = "sha256-P+BcCF7pDaXNIawZPcE2986TWFlI323bC2CHRq8uiaY=";
  };

  cargoHash = "sha256-Ry4hIAvsCINTrHu0llbGjCGAH3cjcjdgZdsACH9bszw=";

  buildInputs = [
    aws-lc
    rust-jemalloc-sys
    zstd
  ];

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    pkg-config
  ];

  cargoBuildFlags = [
    "--package"
    "uv"
  ];

  # Tests require python3
  doCheck = false;

  postInstall =
    lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
      let
        emulator = stdenv.hostPlatform.emulator buildPackages;
      in
      ''
        installShellCompletion --cmd uv \
          --bash <(${emulator} $out/bin/uv generate-shell-completion bash) \
          --fish <(${emulator} $out/bin/uv generate-shell-completion fish) \
          --nushell <(${emulator} $out/bin/uv generate-shell-completion nushell) \
          --zsh <(${emulator} $out/bin/uv generate-shell-completion zsh)
      ''
    )
    # uvx runs the uv next to it, so the wrapper also covers uvx.
    + ''
      wrapProgram $out/bin/uv --set-default UV_TLS_CA_STORE system
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests.uv-python = python3Packages.uv;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Extremely fast Python package installer and resolver, written in Rust";
    longDescription = ''
      `uv` manages project dependencies and environments, with support for lockfiles, workspaces, and more.

      Due to `uv`'s (over)eager fetching of dynamically-linked Python executables,
      as well as vendoring of dynamically-linked libraries within Python modules distributed via PyPI,
      NixOS users can run into issues when managing Python projects.
      See the Nixpkgs Manual entry for `uv` for information on how to mitigate these issues:
      https://nixos.org/manual/nixpkgs/unstable/#sec-uv.

      For building Python projects with `uv` and Nix outside of nixpkgs, check out `uv2nix` at https://github.com/pyproject-nix/uv2nix.
    '';
    homepage = "https://github.com/astral-sh/uv";
    changelog = "https://github.com/astral-sh/uv/blob/${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [
      bengsparks
      GaetanLepage
      prince213
      miniharinn
    ];
    mainProgram = "uv";

    # Builds on 32-bit platforms fails with "out of memory" since at least 0.8.6.
    # We don't place this in `badPlatforms` because cross-compilation on 64-bit
    # machine may work, e.g. `pkgsCross.gnu32.uv`.
    broken = stdenv.buildPlatform.is32bit;
  };
})
