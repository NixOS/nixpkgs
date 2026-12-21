{ mkDerivation, ... }:
mkDerivation {
  path = "usr.sbin/pwd_mkdb";

  meta = {
    description = "Generate password databases";
    mainProgram = "pwd_mkdb";
  };
}
