{ mkDerivation }:
mkDerivation {
  path = "usr.sbin/dhcpleasectl";

  extraPaths = [ "sbin/dhcpleased" ];

  meta.mainProgram = "dhcpleasectl";
}
