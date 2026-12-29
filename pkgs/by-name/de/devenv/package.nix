{
  lib,
  stdenv,
  useMoldLinker,
  fetchFromGitHub,
  gitMinimal,
  makeBinaryWrapper,
  cmake,
  installShellFiles,
  rustPlatform,
  testers,
  cachix,
  nixVersions,
  aws-lc,
  openssl,
  dbus,
  protobuf,
  sqlite,
  pkg-config,
  glibcLocalesUtf8,
  boehmgc,
  libghostty-vt,
  zstd,
  llvmPackages,
  nixd,
  bash,
  devenv, # required to run version test
}:

let
  version = "2.5.0";

  # Keep the Nix fork in sync with devenv's flake.lock.
  devenvNixVersion = "2.36.1";
  devenvNixSrc = fetchFromGitHub {
    name = "devenv-nix-${devenvNixVersion}-source";
    owner = "cachix";
    repo = "nix";
    rev = "5c2e35ac82dcc8ca0b5bf70b7b53a881840efc23";
    hash = "sha256-SeLAGbf9GkWqAEiXW0nEvtlhRIjqtQXuLZLfJk+n+zU=";
  };

  nix_components = (nixVersions.nixComponents_2_36.overrideSource devenvNixSrc).overrideScope (
    finalScope: prevScope: {
      version = devenvNixVersion;
    }
  );
  buildRustPackage = rustPlatform.buildRustPackage.override {
    stdenv = if stdenv.hostPlatform.isLinux then useMoldLinker stdenv else stdenv;
  };
in
buildRustPackage {
  pname = "devenv";
  inherit version;

  src = fetchFromGitHub {
    owner = "cachix";
    repo = "devenv";
    tag = "v${version}";
    hash = "sha256-DBUJVMF2qBcitrZZO4AU3cu5JPm0LXY2V9eKRdQc5ns=";
  };

  cargoHash = "sha256-KYf6guLQmHPPIUuw8fxqryUo76ifsAx14QJFHTivUUU=";

  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail '"pkg-config",' '"pkg-config", "link-dynamic",'
  '';

  env = {
    RUSTFLAGS = "--cfg tracing_unstable";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    DEVENV_IS_RELEASE = true;
  };

  cargoBuildFlags = [
    "-p"
    "devenv"
    "-p"
    "devenv-run-tests"
    "-p"
    "devenv-proxy"
  ];

  nativeBuildInputs = [
    cmake
    installShellFiles
    makeBinaryWrapper
    pkg-config
    protobuf
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    openssl
    sqlite
    dbus
    libghostty-vt
    llvmPackages.clang-unwrapped
    nix_components.nix-expr-c
    nix_components.nix-store-c
    nix_components.nix-util-c
    nix_components.nix-flake-c
    nix_components.nix-cmd-c
    nix_components.nix-fetchers-c
    nix_components.nix-main-c
    zstd
  ];

  nativeCheckInputs = [
    gitMinimal
    bash
  ];

  preCheck = ''
    # Release-mode tests run in deps/ and cannot find the sibling SecretSpec CLI.
    export SECRETSPEC_BIN="$PWD/$releaseDir/secretspec"

    # Initialize git repo for tests that use git-root-relative imports
    pushd $NIX_BUILD_TOP/source
    git init -b main
    git config user.email "test@example.com"
    git config user.name "Test User"
    git add -A
    popd
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    export HOME="$TMPDIR"
  '';

  useNextest = true;
  checkFlags = [
    # Binding a TCP socket is not permitted in the Darwin sandbox.
    "--skip"
    "waits_for_previous_proxy_to_release_control_socket"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # SecretSpec mounts a RAM disk with hdiutil, which the Darwin sandbox prevents.
    "--skip"
    "project_secretspec_records_and_retains_as_path_values"
  ];

  cargoTestFlags = [
    "-p"
    "devenv"
  ];

  postInstall =
    let
      setDefaultLocaleArchive = lib.optionalString (glibcLocalesUtf8 != null) ''
        --set-default LOCALE_ARCHIVE ${glibcLocalesUtf8}/lib/locale/locale-archive
      '';
    in
    ''
      wrapProgram $out/bin/devenv \
        --prefix PATH ":" "$out/bin:${lib.getBin cachix}/bin:${lib.getBin nixd}/bin" \
        ${setDefaultLocaleArchive}

      wrapProgram $out/bin/devenv-run-tests \
        --prefix PATH ":" "$out/bin:${lib.getBin cachix}/bin:${lib.getBin nixd}/bin" \
        ${setDefaultLocaleArchive}

      # Generate manpages
      cargo xtask generate-manpages --out-dir man
      installManPage man/*

      # Generate shell completions (devenv must be in PATH)
      compdir=./completions
      export PATH="$out/bin:$PATH"
      for shell in bash fish zsh; do
        cargo xtask generate-shell-completion $shell --out-dir $compdir
      done

      installShellCompletion --cmd devenv \
        --bash $compdir/devenv.bash \
        --fish $compdir/devenv.fish \
        --zsh $compdir/_devenv
    '';

  passthru.tests = {
    version = testers.testVersion {
      package = devenv;
      command = "export XDG_DATA_HOME=$PWD; devenv version";
    };
  };

  meta = {
    changelog = "https://github.com/cachix/devenv/releases";
    description = "Fast, Declarative, Reproducible, and Composable Developer Environments";
    homepage = "https://github.com/cachix/devenv";
    license = lib.licenses.asl20;
    mainProgram = "devenv";
    maintainers = with lib.maintainers; [
      domenkozar
      sandydoo
      anish
    ];
  };
}
