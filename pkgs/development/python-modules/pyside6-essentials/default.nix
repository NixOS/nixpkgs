{
  mkPythonMetaPackage,
  pyside6,
}:

mkPythonMetaPackage {
  pname = "pyside6-essentials";
  inherit (pyside6) version;
  dependencies = [ pyside6 ];
  meta = {
    description = "Python bindings for Qt (essentials meta package)";
    inherit (pyside6.meta)
      homepage
      changelog
      license
      platforms
      ;
    maintainers = [ ];
  };
}
