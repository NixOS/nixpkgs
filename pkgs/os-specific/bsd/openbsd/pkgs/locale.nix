{ lib, mkDerivation }:
mkDerivation {
  path = "usr.bin/locale";

  meta = {
    description = "Display the current locale and character encoding";
    license = lib.licenses.isc;
    mainProgram = "locale";
  };
}
