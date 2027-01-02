{
  mkKdeDerivation,
  qtsvg,
  qtwebengine,
  kirigami-addons,
  ncurses,
  readline,
}:
mkKdeDerivation {
  pname = "kalgebra";

  extraBuildInputs = [
    qtsvg
    qtwebengine
    # used by mobile frontend
    kirigami-addons
    ncurses
    readline
  ];
}
