{
  lib,
  fetchurl,
  perlPackages,
}:

perlPackages.buildPerlPackage rec {
  pname = "pflogsumm";
  version = "1.3.0";

  src = fetchurl {
    url = "https://athena.linxnet.com/downloads/pflogsumm-${version}.tar.gz";
    hash = "sha256-7fVcBNXwnb2qYsz8FaOa7IVrD76LCHEAddbFMMqbQbo=";
  };

  outputs = [
    "out"
    "man"
  ];
  buildInputs = with perlPackages; [
    ConfigSimple
    DateCalc
  ];

  preConfigure = ''
    touch Makefile.PL
  '';
  doCheck = false;

  installPhase = ''
    mkdir -p "$out/bin"
    mv "pflogsumm" "$out/bin/pflogsumm"

    mkdir -p "$out/share/man/man1"
    mv "pflogsumm.1" "$out/share/man/man1"
  '';

  meta = {
    homepage = "https://athena.linxnet.com/postfix_contrib.html";
    changelog = "https://athena.linxnet.com/downloads/ChangeLog-${version}";
    maintainers = [ lib.maintainers.kamadorueda ];
    description = "Postfix activity overview";
    mainProgram = "pflogsumm";
    license = lib.licenses.gpl2Plus;
  };
}
