{ mkDerivation }:
mkDerivation {
  path = "usr.bin/kdump";
  extraPaths = [
    "sys"
    "usr.bin/ktrace"
  ];

  meta = {
    description = "Display kernel trace data";
    mainProgram = "kdump";
  };
}
