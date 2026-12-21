{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/vmstat";

  meta = {
    description = "Report virtual memory and kernel statistics";
    license =
      with lib.licenses;
      AND [
        bsd3
        bsdOriginal # dkstats.c
      ];
    mainProgram = "vmstat";
  };
}
