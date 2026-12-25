{
  lib,
  mkDerivation,
  libagentx,
  libevent,
}:

mkDerivation {
  path = "libexec/snmpd/snmpd_metrics";

  buildInputs = [
    libagentx
    libevent
  ];

  makeFlags = [ "BINDIR=$(out)/libexec/snmpd" ];

  meta = {
    description = "OpenBSD AgentX subagent for system and network metrics";
    license =
      with lib.licenses;
      AND [
        isc
        bsd2 # pf.c
      ];
  };
}
