{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  makeWrapper,
  perl,
  perlPackages,
  opensp,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "docbook-utils";
  version = "0.6.15";

  src = fetchFromGitHub {
    owner = "devexp-db";
    repo = "docbook-utils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xqDQfAm4cgee8mH0hHUb3PBB37VHB4Sam1/Clatrbyk=";
  };

  patches = [
    # Find perl/nsgmls via PATH (Nix store) and skip building bundled SGML docs
    # (they require DocBook 3.1 DTD/catalog setup).
    ./fix-configure-and-skip-docs.patch
  ];

  strictDeps = true;

  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
    perl
    opensp
  ];

  buildInputs = [
    perl
  ];

  postInstall = ''
    mkdir -p $out/libexec/docbook-utils
    ln -s ${opensp}/bin/onsgmls $out/libexec/docbook-utils/nsgmls
    ln -s ${perlPackages.SGMLSpm}/bin/sgmlspl.pl $out/libexec/docbook-utils/sgmlspl

    wrapProgram $out/bin/jw \
      --prefix PATH : ${
        lib.makeBinPath [
          opensp
          which
          perl
        ]
      }:$out/libexec/docbook-utils \
      --prefix PERL5LIB : ${perlPackages.makePerlPath [ perlPackages.SGMLSpm ]}
  '';

  meta = {
    description = "Shell scripts for managing DocBook documents";
    homepage = "https://github.com/devexp-db/docbook-utils";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "docbook2man";
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
