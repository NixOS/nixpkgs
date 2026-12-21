{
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
    mainProgram = "disklabel";
  };
}
