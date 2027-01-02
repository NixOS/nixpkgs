{
  lib,
  mkDerivation,
  libevent,
}:
mkDerivation {
  path = "sbin/slaacd";

  buildInputs = [ libevent ];

  meta = {
    description = "IPv6 stateless address autoconfiguration daemon";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "slaacd";
  };
}
