{
  qtModule,
  makeQtToolsHook,
  qtbase,
  qtdeclarative,
  qtquicktimeline,
  openssl,
}:

qtModule rec {
  pname = "qtquick3d";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtquicktimeline
  ];
  buildInputs = [ openssl ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6Quick3DTools"
    ];
  };
}
