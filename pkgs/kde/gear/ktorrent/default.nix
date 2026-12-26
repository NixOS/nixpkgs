{
  mkKdeDerivation,
  qtmultimedia,
  qtwebengine,
  taglib,
  libmaxminddb,
}:
mkKdeDerivation {
  pname = "ktorrent";

  extraBuildInputs = [
    qtmultimedia
    qtwebengine
    taglib
    libmaxminddb
  ];
}
