{
  qtModule,
  qtbase,
  qtdeclarative,
  qtquicktimeline,
  openssl,
}:

qtModule {
  pname = "qtquick3d";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtquicktimeline
  ];
  buildInputs = [ openssl ];
}
