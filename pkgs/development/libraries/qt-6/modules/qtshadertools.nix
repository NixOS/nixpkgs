{
  qtModule,
  makeQtToolsHook,
  qtbase,
}:

qtModule rec {
  pname = "qtshadertools";
  propagatedBuildInputs = [ qtbase ];
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6ShaderToolsTools"
    ];
  };
  meta.mainProgram = "qsb";
}
