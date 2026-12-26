{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/kdump";
  extraPaths = [
    "sys"
    "usr.bin/ktrace"
  ];

  meta = {
    description = "Display kernel trace data";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "kdump";
  };
}
