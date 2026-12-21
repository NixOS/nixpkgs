{ mkDerivation }:
mkDerivation {
  path = "usr.sbin/kvm_mkdb";

  meta = {
    description = "Create a kernel symbol database";
    mainProgram = "kvm_mkdb";
  };
}
