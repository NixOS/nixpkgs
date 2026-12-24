{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "freepats";
  version = "20060219";

  src = fetchurl {
    url = "https://freepats.zenvoid.org/freepats-${finalAttrs.version}.tar.bz2";
    hash = "sha256-AmHqEFeyMhg/pHJDLVztsNyjNpilMZMozfGT1LIZPIo=";
  };

  installPhase = ''mkdir "$out"; cp -r . "$out"'';

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Instrument patches, for MIDI synthesizers";
    longDescription = ''
      Freepats is a project to create a free and open set of instrument
      patches, in any format, that can be used with softsynths.
    '';
    homepage = "https://freepats.zenvoid.org/";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.bjornfor ];
  };
})
