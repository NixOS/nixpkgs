{
  lib,
  stdenv,
  fetchurl,
  boost,
  libtool,
  groff,
  ghostscript,
  libgcrypt ? null,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "srecord";
  version = "1.64";

  src = fetchurl {
    url = "mirror://sourceforge/srecord/srecord-${finalAttrs.version}.tar.gz";
    sha256 = "1qk75q0k5vzmm3932q9hqz2gp8n9rrdfjacsswxc02656f3l3929";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    boost
    libtool
    groff
    ghostscript
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    libtool
    groff
    ghostscript # ps2pdf
  ];

  buildInputs = [
    boost
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildInputs = [
    boost
    libtool
    groff
    ghostscript
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    libgcrypt
  ];

  configureFlags = lib.optional (libgcrypt == null) "--without-gcrypt";

  meta = {
    description = "Collection of powerful tools for manipulating EPROM load files";
    homepage = "https://srecord.sourceforge.net/";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.bjornfor ];
    platforms = lib.platforms.unix;
  };
})
