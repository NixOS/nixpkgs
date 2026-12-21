{ mkDerivation }:
mkDerivation {
  path = "sbin/route";

  meta = {
    description = "Display and modify routing tables";
    mainProgram = "route";
  };
}
