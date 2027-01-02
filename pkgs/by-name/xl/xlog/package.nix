{
  lib,
  stdenv,
  fetchurl,
  glib,
  gtk3,
  pkg-config,
  hamlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xlog";
  version = "3.0.3";

  src = fetchurl {
    url = "mirror://savannah/xlog/xlog-${finalAttrs.version}.tar.gz";
    hash = "sha256-WmGXSLgLAyBzz7gigDzTLSFN7D58NHh4q/qJOWtCOWE=";
  };

  # glib-2.62 deprecations
  env.NIX_CFLAGS_COMPILE = "-DGLIB_DISABLE_DEPRECATION_WARNINGS -Wno-old-style-definition";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    glib
    gtk3
    hamlib
  ];

  meta = {
    description = "Amateur radio logging program";
    longDescription = ''
      Xlog is an amateur radio logging program.
      It supports cabrillo, ADIF, trlog (format also used by tlf),
      and EDI (ARRL VHF/UHF contest format) and can import twlog, editest and OH1AA logbook files.
      Xlog is able to do DXCC lookups and will display country information, CQ and ITU zone,
      location in latitude and longitude and distance and heading in kilometers or miles,
      both for short and long path.
    '';
    homepage = "https://www.nongnu.org/xlog";
    maintainers = [ lib.maintainers.mafo ];
    license = lib.licenses.gpl3;
    platforms = lib.platforms.unix;
    mainProgram = "xlog";
    broken = stdenv.hostPlatform.isDarwin;
  };
})
