{
  qtModule,
  qtbase,
  qtdeclarative,
  qtsvg,
  hunspell,
}:

qtModule {
  pname = "qtvirtualkeyboard";
  nativeBuildInputs = [
    qtdeclarative # qmlcachegen
  ];
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtsvg
    hunspell
  ];
}
