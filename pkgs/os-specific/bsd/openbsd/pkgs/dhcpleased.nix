{
  mkDerivation,
  libevent,
  byacc,
}:
mkDerivation {
  path = "sbin/dhcpleased";

  buildInputs = [ libevent ];
  extraNativeBuildInputs = [ byacc ];

  meta = {
    description = "DHCP client for OpenBSD";
    mainProgram = "dhcpleased";
  };
}
