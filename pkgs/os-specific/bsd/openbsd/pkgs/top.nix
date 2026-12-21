{
  lib,
  mkDerivation,
  libcurses,
}:
mkDerivation {
  path = "usr.bin/top";

  buildInputs = [ libcurses ];

  meta = {
    description = "Display system and process statistics";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
      ];
    mainProgram = "top";
  };
}
