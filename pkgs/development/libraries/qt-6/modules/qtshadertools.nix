{
  qtModule,
  qtbase,
}:

qtModule {
  pname = "qtshadertools";
  propagatedBuildInputs = [ qtbase ];
  meta.mainProgram = "qsb";
}
