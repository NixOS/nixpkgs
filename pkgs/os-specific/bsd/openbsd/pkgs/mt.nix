{ lib, mkDerivation }:
mkDerivation {
  path = "bin/mt";

  meta = {
    description = "Control magnetic tape drives";
    license = lib.licenses.bsd3;
    mainProgram = "mt";
  };
}
