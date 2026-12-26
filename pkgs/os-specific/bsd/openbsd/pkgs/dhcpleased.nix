{
  mkDerivation,
  libevent,
  byacc,
}:
mkDerivation {
  path = "sbin/dhcpleased";

  buildInputs = [ libevent ];
  extraNativeBuildInputs = [ byacc ];
}
