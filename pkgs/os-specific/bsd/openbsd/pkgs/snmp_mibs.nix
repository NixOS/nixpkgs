{ lib, mkDerivation }:

mkDerivation {
  pname = "snmp-mibs";
  path = "share/snmp";
  noCC = true;

  makeFlags = [ "BINDIR=$(out)/share" ];

  preInstall = ''
    mkdir -p "$out/share/snmp/mibs"
  '';

  meta = {
    description = "Management Information Base (MIB) files for OpenBSD's SNMP daemon";
    license =
      with lib.licenses;
      AND [
        isc # OpenBSD
        bsd2 # IETF and IANA
        free # Older IETF MIBs
      ];
  };
}
