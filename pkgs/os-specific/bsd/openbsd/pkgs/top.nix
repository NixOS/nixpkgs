{
  mkDerivation,
  libcurses,
}:
mkDerivation {
  path = "usr.bin/top";

  buildInputs = [ libcurses ];

  meta = {
    description = "Display system and process statistics";
    mainProgram = "top";
  };
}
