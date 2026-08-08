{
  qtModule,
  qtbase,
  qtconnectivity,
  qtdeclarative,
  qtwebsockets,
}:

qtModule {
  pname = "qtremoteobjects";
  propagatedBuildInputs = [
    qtbase
    qtconnectivity
    qtdeclarative
    qtwebsockets
  ];
}
