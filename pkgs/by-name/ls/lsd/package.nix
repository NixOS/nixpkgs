{
  lib,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  pandoc,
  pkg-config,
  libgit2,
  testers,
  lsd,
  git,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lsd";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "lsd-rs";
    repo = "lsd";
    rev = "v${finalAttrs.version}";
    hash = "sha256-BDwptBRGy2IGc3FrgFZ1rt/e1bpKs1Y0C3H4JfqRqHc=";
  };

  cargoHash = "sha256-TcC8ZY8Xv0076bLrprXGPh5nyGnR2NRnGeuTSEK4+Gg=";

  nativeBuildInputs = [
    installShellFiles
    pandoc
    pkg-config
  ];

  buildInputs = [
    libgit2
  ];

  env.SHELL_COMPLETIONS_DIR = "completions";

  postInstall = ''
    pandoc --standalone --to man doc/lsd.md -o lsd.1
    installManPage lsd.1

    installShellCompletion --cmd lsd \
      --bash $SHELL_COMPLETIONS_DIR/lsd.bash \
      --fish $SHELL_COMPLETIONS_DIR/lsd.fish \
      --zsh $SHELL_COMPLETIONS_DIR/_lsd
  '';

  nativeCheckInputs = [ git ];

  passthru.tests.version = testers.testVersion { package = lsd; };

  meta = {
    homepage = "https://github.com/lsd-rs/lsd";
    description = "Next gen ls command";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      zowoq
      SuperSandro2000
    ];
    mainProgram = "lsd";
  };
})
