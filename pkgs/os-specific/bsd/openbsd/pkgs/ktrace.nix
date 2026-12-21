{ mkDerivation }:
mkDerivation {
  path = "usr.bin/ktrace";

  meta = {
    description = "Enable kernel process tracing";
    mainProgram = "ktrace";
  };
}
