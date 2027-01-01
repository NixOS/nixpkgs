{
  qtModule,
  qtbase,
  qtdeclarative,
  qtmultimedia,
}:

qtModule {
  pname = "qtcharts";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtmultimedia
  ];
}
