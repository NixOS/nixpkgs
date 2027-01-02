{
  mkKdeDerivation,
  doxygen,
  qt5compat,
  boost,
  gmp,
  openssl,
}:
mkKdeDerivation {
  pname = "libktorrent";

  extraNativeBuildInputs = [ doxygen ];
  extraBuildInputs = [ qt5compat ];
  extraPropagatedBuildInputs = [
    boost
    gmp
    openssl
  ];
}
