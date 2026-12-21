{
  mkDerivation,
  mandoc,
}:
mkDerivation {
  path = "sbin/fdisk";
  extraNativeBuildInputs = [ mandoc ];

  meta = {
    description = "Edit disk partition tables";
    mainProgram = "fdisk";
  };
}
