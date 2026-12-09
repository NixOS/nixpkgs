{ qtModule, qtdeclarative }:

qtModule {
  pname = "qtquickcontrols2";
  propagatedBuildInputs = [ qtdeclarative ];
  nativeBuildInputs = [
    qtdeclarative # qmlcachegen
  ];
  outputs = [
    "out"
    "dev"
    "bin"
  ];
}
