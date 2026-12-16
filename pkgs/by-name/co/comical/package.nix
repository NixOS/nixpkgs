{
  lib,
  stdenv,
  fetchurl,
  hexdump,
  wxwidgets_3_2,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "comical";
  version = "0.8";

  src = fetchurl {
    url = "mirror://sourceforge/comical/comical-${finalAttrs.version}.tar.gz";
    hash = "sha256-C2UnzAayWpNwQfHrJI0P2IHPBVNiCXA2uTmBf3hauF4=";
  };

  patches = [
    ./wxgtk-3.2.patch
  ];

  postPatch = ''
    substituteInPlace Makefile src/Makefile \
      --replace-fail '`wx-config' '`${lib.getExe' (lib.getDev wxwidgets_3_2) "wx-config"}'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    hexdump
  ];

  buildInputs = [
    wxwidgets_3_2
    zlib
  ];

  makeFlags = [
    "prefix=${placeholder "out"}"
    "CC=${stdenv.cc.targetPrefix}cc"
    "CXX=${stdenv.cc.targetPrefix}c++"
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";

  preInstall = ''
    mkdir -p $out/bin
  '';

  meta = {
    description = "Viewer of CBR and CBZ files, often used to store scanned comics";
    homepage = "https://comical.sourceforge.net/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = with lib.platforms; unix;
    mainProgram = "comical";
  };
})
