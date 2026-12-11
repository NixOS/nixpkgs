{ mkDerivation, bashNonInteractive }:

mkDerivation {
  path = "usr.bin/genassym";

  buildInputs = [ bashNonInteractive ]; # Shebang of bin/genassym
}
