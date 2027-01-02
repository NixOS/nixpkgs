{ lib, mkDerivation }:
mkDerivation {
  path = "bin/domainname";

  meta = {
    description = "Display or set the YP domain name";
    license = lib.licenses.bsd3;
    mainProgram = "domainname";
  };
}
