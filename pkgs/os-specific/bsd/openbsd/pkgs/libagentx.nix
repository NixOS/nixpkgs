{ lib, mkDerivation }:
mkDerivation {
  path = "lib/libagentx";

  preIncludes = ''
    mkdir -p "$out/include"
  '';

  meta = {
    description = "OpenBSD library for implementing AgentX subagents";
    license = lib.licenses.isc;
  };
}
