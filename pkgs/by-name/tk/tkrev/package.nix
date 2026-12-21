{
  lib,
  stdenv,
  fetchurl,
  tcl,
  tk,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tkrev";
  version = "9.6.3";

  src = fetchurl {
    url = "mirror://sourceforge/tkcvs/tkrev_${finalAttrs.version}.tar.gz";
    sha256 = "sha256-SrGJBcZHqjK85xNmnZEWHDtBG+s9H67LepUwdJfF59I=";
  };

  buildInputs = [
    tcl
    tk
  ];

  patchPhase = ''
    for file in tkrev/tkrev.tcl tkdiff/tkdiff; do
        substituteInPlace "$file" \
            --replace "exec wish" "exec ${tk}/bin/wish"
    done
  '';

  installPhase = ''
    ./doinstall.tcl $out
  '';

  meta = {
    homepage = "https://tkcvs.sourceforge.io";
    description = "TCL/TK GUI for cvs and subversion";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
