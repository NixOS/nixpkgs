{
  mkDerivation,
  libevent,
}:
mkDerivation {
  path = "sbin/slaacd";

  buildInputs = [ libevent ];
}
