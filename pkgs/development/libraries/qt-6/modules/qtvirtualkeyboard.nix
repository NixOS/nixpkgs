{
  qtModule,
  qtbase,
  qtdeclarative,
  qtmultimedia,
  qtsvg,
  hunspell,
}:

qtModule {
  pname = "qtvirtualkeyboard";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtmultimedia
    qtsvg
    hunspell
  ];
}
