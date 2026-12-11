{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  bashNonInteractive,
  perl,
  wdiff,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.8";
  pname = "pkgdiff";

  src = fetchFromGitHub {
    owner = "lvc";
    repo = "pkgdiff";
    rev = finalAttrs.version;
    sha256 = "sha256-/xhORi/ZHC4B2z6UYPOvDzfgov1DcozRjX0K1WYrqXM=";
  };

  strictDeps = true;
  __structuredAttrs = true;
  buildInputs = [
    bashNonInteractive # Shebangs of java-dump.sh and rfcdiff-1.41-CUSTOM.sh
    perl
  ];
  nativeBuildInputs = [
    makeWrapper
    perl # Runs Makefile.pl
  ];

  dontBuild = true;

  makeFlags = [ "prefix=$(out)" ];

  postInstall = ''
    wrapProgram $out/bin/pkgdiff --prefix PATH : ${lib.makeBinPath [ wdiff ]}
  '';

  meta = {
    description = "Tool for visualizing changes in Linux software packages";
    homepage = "https://lvc.github.io/pkgdiff/";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "pkgdiff";
  };
})
