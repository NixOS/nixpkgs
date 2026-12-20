{
  lib,
  mkDerivation,
  byacc,
  libevent,
  libressl,
  libutil,
  snmp_mibs,
  snmpd_metrics,
}:

mkDerivation {
  path = "usr.sbin/snmpd";

  extraNativeBuildInputs = [ byacc ];

  buildInputs = [
    libevent
    libressl
    libutil
  ];

  makeFlags = [ "DPADD=" ];

  # OpenBSD's yacc includes these headers in generated parsers.
  env.NIX_CFLAGS_COMPILE = "-include stdlib.h -include string.h";

  postPatch = ''
    substituteInPlace usr.sbin/snmpd/snmpd.h \
      --replace-fail /usr/libexec/snmpd ${snmpd_metrics}/libexec/snmpd
    substituteInPlace usr.sbin/snmpd/parse.y \
      --replace-fail /usr/share/snmp/mibs ${snmp_mibs}/share/snmp/mibs
  '';

  meta = {
    description = "Simple Network Management Protocol (SNMP) daemon";
    license = lib.licenses.isc;
    mainProgram = "snmpd";
  };
}
