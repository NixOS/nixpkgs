# This file was generated and will be overwritten by ./generate.sh

{
  stdenv,
  fetchurl,
  lib,
}:

stdenv.mkDerivation {
  pname = "python315-docs-texinfo";
  version = "3.15.3";

  src = fetchurl {
    url = "https://www.python.org/ftp/python/doc/3.15.3/python-3.15.3-docs-texinfo.tar.bz2";
    sha256 = "sha256-AMi6aMNio6GuUjcm8Ydmsr0MwbSQZNHpfPxI2znR4D4=";
  };
  installPhase = ''
    mkdir -p $out/share/info
    cp ./python.info $out/share/info
  '';
  meta = {
    maintainers = with lib.maintainers; [
      panicgh
    ];
  };
}
