{
  qtModule,
  lib,
  stdenv,
  qtbase,
  qtquick3d,
}:

qtModule {
  pname = "qtquickeffectmaker";
  propagatedBuildInputs = [
    qtbase
    qtquick3d
  ];

  # Upstream explicitly skips the build when CMAKE_CROSSCOMPILING is set
  meta.broken = !lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform;
  meta.mainProgram = "qqem";
}
