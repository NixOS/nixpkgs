{
  buildPythonPackage,
  remctl,
}:

buildPythonPackage {
  pname = "pyremctl";
  format = "setuptools";

  inherit (remctl)
    meta
    src
    version
    ;
  setSourceRoot = "sourceRoot=$(echo */python)";

  buildInputs = [ remctl ];
}
