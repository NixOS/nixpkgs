{ mkDerivation }:
mkDerivation {
  path = "bin/mt";

  meta = {
    description = "Control magnetic tape drives";
    mainProgram = "mt";
  };
}
