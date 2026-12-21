{
  mkKdeDerivation,
  shared-mime-info,
  kdsingleapplication,
}:
mkKdeDerivation {
  pname = "kleopatra";

  extraNativeBuildInputs = [ shared-mime-info ];
  extraBuildInputs = [ kdsingleapplication ];
}
