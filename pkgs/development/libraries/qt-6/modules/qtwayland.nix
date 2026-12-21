{
  lib,
  qtModule,
  qtbase,
  qtdeclarative,
  libdrm,
}:

qtModule {
  pname = "qtwayland";

  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  buildInputs = [ libdrm ];

  meta = {
    platforms = lib.platforms.unix;
    badPlatforms = lib.platforms.darwin;
  };
}
