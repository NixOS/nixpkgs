{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  installShellFiles,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rbenv";
  version = "1.3.2";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ installShellFiles ];
  # Shebangs of the libexec scripts
  buildInputs = [ bashNonInteractive ];

  src = fetchFromGitHub {
    owner = "rbenv";
    repo = "rbenv";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-vkwYl+cV5laDfevAHfju5G+STA3Y+wcMBtW1NWzJ4po=";
  };

  postPatch = ''
    patchShebangs src/configure
    pushd src
  '';

  installPhase = ''
    popd
    mkdir -p $out/bin
    mv libexec $out
    ln -s $out/libexec/rbenv $out/bin/rbenv
    installManPage share/man/man1/rbenv.1

    installShellCompletion --zsh completions/_rbenv
    installShellCompletion --bash completions/rbenv.bash
  '';

  meta = {
    description = "Version manager tool for the Ruby programming language on Unix-like systems";
    longDescription = ''
      Use rbenv to pick a Ruby version for your application and guarantee that your development environment matches production.
      Put rbenv to work with Bundler for painless Ruby upgrades and bulletproof deployments.
    '';
    homepage = "https://github.com/rbenv/rbenv";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fzakaria ];
    mainProgram = "rbenv";
    platforms = lib.platforms.all;
  };
})
