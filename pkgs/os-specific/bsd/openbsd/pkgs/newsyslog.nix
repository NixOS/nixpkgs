{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/newsyslog";

  meta = {
    description = "Rotate log files";
    license =
      with lib.licenses;
      AND [
        bsd2
        isc
      ];
    mainProgram = "newsyslog";
  };
}
