{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssh,
  openssl,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosh";
  version = "0.4.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tomhrr";
    repo = "cosh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IGLLOBT+UxdB4PUVvnGGvLu4zh+rUdq6jdIQk+wFiQ4=";
  };

  cargoHash = "sha256-UeqgD7gQXllkIUXKTVtXi/NTBhRNNkHSesFECR+vbrs=";

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
  ];

  buildInputs = [
    openssl
    sqlite
  ];

  outputs = [
    "out"
    "doc"
  ];

  # Remove hardcoded paths
  postPatch = ''
    substituteInPlace lib/ssh-agent.ch \
      --replace-fail "/usr/bin/ssh-add" "${lib.getBin openssh}/bin/ssh-add" \
      --replace-fail "/usr/bin/ssh-agent" "${lib.getBin openssh}/bin/ssh-agent"
  ''
  +
    # sqlx-core 0.5.13 relies on never-type fallback to `()` for discarded
    # `recv_expect` results. rustc ≥ 1.100 falls back to `!`, which doesn’t
    # implement Decode (rust-lang/rust#148922). Pin `()` explicitly in the
    # vendored crate so Cargo.lock/cargoHash stay untouched.
    #
    # This issue has been reported by email to Cosh’s maker with a request for
    # a new release if/when fixed.
    /* bash */ ''
      substituteInPlace $cargoDepsCopy/source-registry-*/sqlx-core-0.5.13/src/postgres/connection/executor.rs \
        --replace-fail '.recv_expect(MessageFormat::ParseComplete)' '.recv_expect::<()>(MessageFormat::ParseComplete)'
      substituteInPlace $cargoDepsCopy/source-registry-*/sqlx-core-0.5.13/src/postgres/copy.rs \
        --replace-fail '.recv_expect(MessageFormat::ReadyForQuery)' '.recv_expect::<()>(MessageFormat::ReadyForQuery)' \
        --replace-fail '.recv_expect(MessageFormat::CommandComplete).await?;' '.recv_expect::<()>(MessageFormat::CommandComplete).await?;'
    '';

  # Makefile expects the binary at target/release/cosh, but the already-ran
  # cargoBuildHook builds with --target, so the binary ends up @
  # target/<triple>/release/cosh; symlinking to avoid a second full `cargo
  # build` (which would lack cargoBuildHook flags). However, running the
  # Makefile means we don’t need to manually specify or compile *.ch
  # files — which allows this package definition to just build upstream’s
  # expected setup.
  postBuild = ''
    cosh_bin=$(find target -name cosh -type f -executable | head -n 1)
    mkdir -p "target/release"
    ln -sf "$PWD/$cosh_bin" target/release/cosh
    make all prefix="$out"
  '';

  doCheck = true;

  checkFlags = [
    "--skip=append_redirect_test"
    "--skip=no_zombies"
  ];

  postInstall = ''
    make install prefix="$out"
    mkdir -p "$doc/share/cosh"
    cp -Tr doc/ "$doc/share/cosh"
  '';

  meta = {
    description = "Concatenative command-line shell";
    # VM’s parallelism requires epoll
    platforms = lib.platforms.linux;
    mainProgram = "cosh";
    homepage = "https://github.com/tomhrr/cosh";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ toastal ];
  };
})
