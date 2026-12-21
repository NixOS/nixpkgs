{
  mkDerivation,
  libevent,
}:
mkDerivation {
  path = "sbin/slaacd";

  buildInputs = [ libevent ];

  meta = {
    description = "IPv6 stateless address autoconfiguration daemon";
    mainProgram = "slaacd";
  };
}
