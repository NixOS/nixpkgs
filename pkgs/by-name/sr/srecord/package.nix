{
  lib,
  stdenv,
  fetchurl,
  boost,
  libtool,
  groff,
  ghostscript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "srecord";
  version = "1.64";

  src = fetchurl {
    url = "mirror://sourceforge/srecord/srecord-${finalAttrs.version}.tar.gz";
    sha256 = "1qk75q0k5vzmm3932q9hqz2gp8n9rrdfjacsswxc02656f3l3929";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    libtool
    groff
    ghostscript # ps2pdf
  ];

  buildInputs = [ boost ];

  configureFlags = [
    "--without-gcrypt"
  ];

  meta = {
    description = "Collection of powerful tools for manipulating EPROM load files";
    homepage = "https://srecord.sourceforge.net/";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.bjornfor ];
    platforms = lib.platforms.unix;
  };
})
