{
  lib,
  mkDerivation,
  libressl,
  libutil,
}:

mkDerivation {
  path = "usr.bin/snmp";

  buildInputs = [
    libressl
    libutil
  ];

  makeFlags = [ "DPADD=" ];

  meta = {
    description = "Simple Network Management Protocol (SNMP) client";
    license = lib.licenses.isc;
    mainProgram = "snmp";
  };
}
