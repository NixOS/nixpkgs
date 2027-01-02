{ lib, mkDerivation }:

mkDerivation {
  path = "sbin/mount";
  patches = [ ./search-path.patch ];

  meta = {
    description = "Attach file systems to the directory tree";
    license = lib.licenses.bsd3;
    mainProgram = "mount";
  };
}
