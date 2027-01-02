{ qtModule, qtdeclarative }:

qtModule {
  pname = "qtgraphicaleffects";
  propagatedBuildInputs = [ qtdeclarative ];
  nativeBuildInputs = [
    qtdeclarative # qmlcachegen
  ];
  outputs = [
    "out"
    "dev"
  ];
}
