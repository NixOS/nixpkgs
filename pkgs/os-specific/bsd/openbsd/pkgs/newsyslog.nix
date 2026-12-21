{ mkDerivation }:
mkDerivation {
  path = "usr.bin/newsyslog";

  meta = {
    description = "Rotate log files";
    mainProgram = "newsyslog";
  };
}
