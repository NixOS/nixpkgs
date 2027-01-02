{
  lib,
  stdenv,
  fetchurl,
  fltk_1_4,
  libjpeg,
  eudev,
  pkg-config,
}:

stdenv.mkDerivation rec {
  version = "2.1.00";
  pname = "flrig";

  src = fetchurl {
    url = "mirror://sourceforge/fldigi/flrig-${version}.tar.gz";
    hash = "sha256-NCh1iNHL/wgVE6wdVKkRiYpr/eOlyjvYgfgGdwTxShI=";
  };

  buildInputs = [
    fltk_1_4
    libjpeg
    eudev
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  env.FLTK_CONFIG = lib.getExe' (lib.getDev fltk_1_4) "fltk-config";

  meta = {
    description = "Digital modem rig control program";
    homepage = "https://sourceforge.net/projects/fldigi/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dysinger ];
    platforms = lib.platforms.linux;
    mainProgram = "flrig";
  };
}
