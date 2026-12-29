{
  qtModule,
  makeQtToolsHook,
  qtbase,
  qtdeclarative,
}:

qtModule rec {
  pname = "qtlottie";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6LottieTools"
    ];
  };
}
