{
  lib,
  mkDerivation,
  libressl,
}:

mkDerivation {
  path = "usr.bin/snmp";

  buildInputs = [ libressl ];

  meta = {
    description = "Simple Network Management Protocol (SNMP) client";
    license = lib.licenses.isc;
    mainProgram = "snmp";
  };
}
