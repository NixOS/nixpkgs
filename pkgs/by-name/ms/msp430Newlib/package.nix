{
  stdenvNoCC,
  lndir,
  newlib,
  msp430GccSupport,
}:

stdenvNoCC.mkDerivation {
  pname = "msp430-${newlib.pname}";
  inherit (newlib) version;
  inherit newlib;
  inherit msp430GccSupport;

  preferLocalBuild = true;
  allowSubstitutes = false;

  # Fix problem where when used with pkgsCross.msp430.any-packges would
  # fail because lndir would use msp430's lndir instead of native by builder
  nativeBuildInputs = [ lndir ];

  buildCommand = ''
    mkdir $out
    lndir -silent $newlib $out
    lndir -silent $msp430GccSupport/include $out/${newlib.incdir}
    lndir -silent $msp430GccSupport/lib $out/${newlib.libdir}
  '';

  passthru = {
    inherit (newlib) incdir libdir;
  };

  meta = {
    platforms = [ "msp430-none" ];
  };
}
