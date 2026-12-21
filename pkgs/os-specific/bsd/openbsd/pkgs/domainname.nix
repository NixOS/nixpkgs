{ mkDerivation }:
mkDerivation {
  path = "bin/domainname";

  meta = {
    description = "Display or set the YP domain name";
    mainProgram = "domainname";
  };
}
