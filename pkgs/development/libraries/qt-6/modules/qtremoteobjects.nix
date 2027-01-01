{
  qtModule,
  makeQtToolsHook,
  qtbase,
  qtconnectivity,
  qtdeclarative,
  qtwebsockets,
}:

qtModule rec {
  pname = "qtremoteobjects";
  propagatedBuildInputs = [
    qtbase
    qtconnectivity
    qtdeclarative
    qtwebsockets
  ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6RemoteObjectsTools"
    ];
  };
}
