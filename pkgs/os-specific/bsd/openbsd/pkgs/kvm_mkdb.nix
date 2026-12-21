{ lib, mkDerivation }:
mkDerivation {
  path = "usr.sbin/kvm_mkdb";

  meta = {
    description = "Create a kernel symbol database";
    license = lib.licenses.bsd3;
    mainProgram = "kvm_mkdb";
  };
}
