{ mkDerivation }:
mkDerivation {
  path = "usr.sbin/dev_mkdb";

  meta = {
    description = "Create the device database";
    mainProgram = "dev_mkdb";
  };
}
