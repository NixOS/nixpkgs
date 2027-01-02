{ lib, mkDerivation, ... }:
mkDerivation {
  path = "usr.sbin/pwd_mkdb";

  meta = {
    description = "Generate password databases";
    license = lib.licenses.bsd3;
    mainProgram = "pwd_mkdb";
  };
}
