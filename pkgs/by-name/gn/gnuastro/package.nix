{
  lib,
  stdenv,
  fetchurl,
  libtool,
  cfitsio,
  curl,
  ghostscript,
  gsl,
  libgit2,
  libjpeg,
  libtiff,
  lzlib,
  wcslib,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gnuastro";
  version = "0.24";

  src = fetchurl {
    url = "mirror://gnu/gnuastro/gnuastro-${finalAttrs.version}.tar.gz";
    hash = "sha256-xOZAHu5dgWGbgtjRimRHhRs24HVBGOv1vfrHoDGU+YE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ libtool ];

  buildInputs = [
    bashNonInteractive # Shebangs of the astscript-* scripts
    cfitsio
    curl
    ghostscript
    gsl
    libgit2
    libjpeg
    libtiff
    lzlib
    wcslib
  ];

  enableParallelBuilding = true;

  hardeningDisable = lib.optionals stdenv.hostPlatform.isDarwin [ "format" ];

  meta = {
    description = "GNU astronomy utilities and library";
    homepage = "https://www.gnu.org/software/gnuastro/";
    changelog = "https://git.savannah.gnu.org/cgit/gnuastro.git/plain/NEWS?id=gnuastro_v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ sikmir ];
  };
})
