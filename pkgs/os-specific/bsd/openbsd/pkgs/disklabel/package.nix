{
  lib,
  mkDerivation,
  mandoc,
}:
mkDerivation {
  path = "sbin/disklabel";
  extraNativeBuildInputs = [
    mandoc
  ];

  meta = {
    description = "Read and write disk labels";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc
      ];
    mainProgram = "disklabel";
  };
}
