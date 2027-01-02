{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  # nativeBuildInputs
  gpgme,
  installShellFiles,
  pkg-config,
  python3,
  writableTmpDirAsHomeHook,
  capnproto,

  # buildInputs
  libgpg-error,
  nettle_3,
  openssl,
  libxcb,
  libgit2,
  aws-lc,

  # gtk GUI
  gdk-pixbuf,
  pango,
  gtk4,
  libadwaita,

  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  version = "0.8.0-unstable-2026-07-27";
  pname = "ripasso-cursive";

  src = fetchFromGitHub {
    owner = "cortex";
    repo = "ripasso";
    rev = "25f855dfc3232e6e2a641896b5f9773d76311004";
    hash = "sha256-otWQwwLbh+OuVOrzGlzDed+z+KEhLDRQoZpG5hH4HCE=";
  };

  cargoHash = "sha256-7LDncvj5jhH/69ghNCo2KzS4J6PHG82ks7ybPlHeL48=";

  nativeBuildInputs = [
    gpgme
    installShellFiles
    pkg-config
    python3
    rustPlatform.bindgenHook
    writableTmpDirAsHomeHook
    capnproto
  ];

  buildInputs = [
    gpgme
    libgpg-error
    nettle_3
    openssl
    libxcb
    libgit2
    aws-lc

    # gtk GUI
    gdk-pixbuf
    pango
    gtk4
    libadwaita
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Fails in the darwin sandbox with:
    # Attempted to create a NULL object.
    # event loop thread panicked
    "--skip=pass::pass_tests::test_add_recipient_not_in_key_ring"
  ];

  postInstall = ''
    installManPage target/man-page/cursive/ripasso-cursive.1
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Simple password manager written in Rust";
    mainProgram = "ripasso-cursive";
    homepage = "https://github.com/cortex/ripasso";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ sgo ];
    platforms = lib.platforms.unix;
  };
})
