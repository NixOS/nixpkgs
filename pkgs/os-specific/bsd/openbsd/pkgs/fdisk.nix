{
  lib,
  mkDerivation,
  mandoc,
}:
mkDerivation {
  path = "sbin/fdisk";
  extraNativeBuildInputs = [ mandoc ];

  meta = {
    description = "Edit disk partition tables";
    license = lib.licenses.isc;
    mainProgram = "fdisk";
  };
}
