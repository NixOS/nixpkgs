{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gettext,
  installShellFiles,
  pkg-config,
  libarchive,
  openssl,
  pacman,
  git,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "paru";
  version = "2.2.1";

  src = fetchFromGitHub {
    owner = "Morganamilo";
    repo = "paru";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s8BjtJKDr331Q2q3dr8ZMloIcsnIFQukR3ibgn0E3FQ=";
  };

  cargoHash = "sha256-nyYZiz8iMfas83LbkYBhYHQkToL4FGUB9nbg3hyJD4A=";

  postPatch = ''
    substituteInPlace tests/startup.rs \
      --replace-fail "/bin/cat" "cat"
  '';

  nativeBuildInputs = [
    gettext
    installShellFiles
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    libarchive
    openssl
    pacman
  ];

  postBuild = ''
    sh ./scripts/mkmo locale/
  '';

  nativeCheckInputs = [
    git
  ];

  postInstall = ''
    installManPage man/paru.8 man/paru.conf.5
    installShellCompletion --name paru.bash --bash completions/bash
    installShellCompletion --name paru.fish --fish completions/fish
    installShellCompletion --name _paru --zsh completions/zsh
    cp -r locale "$out/share/"
  '';

  meta = {
    description = "Feature packed AUR helper";
    homepage = "https://github.com/Morganamilo/paru";
    changelog = "https://github.com/Morganamilo/paru/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ wegank ];
    mainProgram = "paru";
    platforms = lib.platforms.linux;
  };
})
