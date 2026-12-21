{ mkDerivation }:
mkDerivation {
  path = "bin/md5";

  meta = {
    description = "Compute checksums and message digests";
    mainProgram = "md5";
  };
}
