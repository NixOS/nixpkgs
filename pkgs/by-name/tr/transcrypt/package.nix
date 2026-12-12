{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  git,
  makeWrapper,
  openssl,
  coreutils,
  util-linux,
  gnugrep,
  gnused,
  gawk,
  testers,
  transcrypt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "transcrypt";
  version = "2.3.2";

  src = fetchFromGitHub {
    owner = "elasticdog";
    repo = "transcrypt";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-OWLkgvhnQ9BqN+OTXnvAI3BWsO4RdzmJeWDYyFhfcJs=";
  };

  strictDeps = true;
  __structuredAttrs = true;
  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [
    bashNonInteractive # Shebang of transcrypt
    git
    openssl
    coreutils
    util-linux
    gnugrep
    gnused
    gawk
  ];

  installPhase = ''
    install -m 755 -D transcrypt $out/bin/transcrypt
    install -m 644 -D man/transcrypt.1 $out/share/man/man1/transcrypt.1
    install -m 644 -D contrib/bash/transcrypt $out/share/bash-completion/completions/transcrypt
    install -m 644 -D contrib/zsh/_transcrypt $out/share/zsh/site-functions/_transcrypt

    wrapProgram $out/bin/transcrypt \
      --prefix PATH : "${
        lib.makeBinPath [
          git
          openssl
          coreutils
          util-linux
          gnugrep
          gnused
          gawk
        ]
      }"

    cat > $out/bin/transcrypt-depspathprefix << EOF
    #!${stdenv.shell}
    echo "${
      lib.makeBinPath [
        git
        openssl
        coreutils
        gawk
      ]
    }:"
    EOF
    chmod +x $out/bin/transcrypt-depspathprefix
  '';

  passthru.tests.version = testers.testVersion {
    package = transcrypt;
    command = "transcrypt --version";
    version = "transcrypt ${finalAttrs.version}";
  };

  meta = {
    description = "Transparently encrypt files within a Git repository";
    longDescription = ''
      A script to configure transparent encryption of sensitive files stored in
      a Git repository. Files that you choose will be automatically encrypted
      when you commit them, and automatically decrypted when you check them
      out. The process will degrade gracefully, so even people without your
      encryption password can safely commit changes to the repository's
      non-encrypted files.
    '';
    homepage = "https://github.com/elasticdog/transcrypt";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
})
