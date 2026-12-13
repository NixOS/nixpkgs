{
  lib,
  stdenv,
  bashNonInteractive,
  coreutils,
  curl,
  diffutils,
  gawk,
  gnugrep,
  gnused,
  hexdump,
  openssl,
  makeWrapper,
  fetchFromGitHub,
  installShellFiles,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "dehydrated";
  version = "0.7.2";

  src = fetchFromGitHub {
    owner = "dehydrated-io";
    repo = "dehydrated";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-xDDYqP6oxJt0NPgHtHV1xQKUxVc8JQxWekXwxezggtE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  # Shebangs of dehydrated and the example hook
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    installManPage docs/man/dehydrated.1

    mkdir -p "$out/share/docs/dehydrated"
    cp docs/*.md "$out/share/docs/dehydrated"
    cp -r docs/examples "$out/share/docs/dehydrated"
    cp {CHANGELOG,LICENSE,README.md} "$out/share/docs/dehydrated"

    mkdir -p $out/bin
    cp -a dehydrated $out/bin
    wrapProgram "$out/bin/dehydrated" --prefix PATH : "${
      lib.makeBinPath [
        openssl
        coreutils
        gnused
        gnugrep
        diffutils
        curl
        gawk
        hexdump
      ]
    }"
  '';

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    description = "Letsencrypt/acme client implemented as a shell-script";
    mainProgram = "dehydrated";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.pstn ];
  };
})
