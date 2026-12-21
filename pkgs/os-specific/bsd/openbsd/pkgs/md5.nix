{ lib, mkDerivation }:
mkDerivation {
  path = "bin/md5";

  meta = {
    description = "Compute checksums and message digests";
    license =
      with lib.licenses;
      AND [
        bsd3 # cksum.1
        isc
      ];
    mainProgram = "md5";
  };
}
