{ mkDerivation }:
mkDerivation {
  path = "usr.bin/pkill";

  meta = {
    description = "Find or signal processes by name";
    mainProgram = "pkill";
  };
}
