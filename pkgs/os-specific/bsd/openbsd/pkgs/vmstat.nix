{ mkDerivation }:
mkDerivation {
  path = "usr.bin/vmstat";

  meta = {
    description = "Report virtual memory and kernel statistics";
    mainProgram = "vmstat";
  };
}
