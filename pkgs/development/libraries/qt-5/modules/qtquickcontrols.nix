{ qtModule, qtdeclarative }:

qtModule {
  pname = "qtquickcontrols";
  propagatedBuildInputs = [ qtdeclarative ];
  nativeBuildInputs = [
    qtdeclarative # qmlcachegen
  ];
}
