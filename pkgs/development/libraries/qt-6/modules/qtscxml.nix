{
  qtModule,
  makeQtToolsHook,
  qtbase,
  qtdeclarative,
}:

qtModule rec {
  pname = "qtscxml";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6ScxmlTools"
    ];
  };
}
