{
  lib,
  mkDerivation,
  libagentx,
  libevent,
  libkvm,
}:

mkDerivation {
  path = "libexec/snmpd/snmpd_metrics";

  buildInputs = [
    libagentx
    libevent
    libkvm
  ];

  makeFlags = [
    "BINDIR=$(out)/libexec/snmpd"
    "DPADD=" # The libraries come from buildInputs.
  ];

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
