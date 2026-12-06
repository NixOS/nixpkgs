{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  libiconv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcddb";
  version = "1.3.2";

  src = fetchurl {
    url = "mirror://sourceforge/libcddb/libcddb-${finalAttrs.version}.tar.bz2";
    sha256 = "0fr21a7vprdyy1bq6s99m0x420c9jm5fipsd63pqv8qyfkhhxkim";
  };

  patches = [
    # fix build with gcc 14 and clang 23
    (fetchpatch {
      name = "fix-socket-pointer-types.patch";
      url = "https://gitweb.gentoo.org/repo/gentoo.git/plain/media-libs/libcddb/files/libcddb-1.3.2-c99.patch?id=9ac0362c574177fffdecb1c7e63c6dfbf3b379de";
      hash = "sha256-rYSeNQgYP8CY4WopFpfKpD18MU19kkFFSGcoengUP1M=";
    })
  ];

  buildInputs = [ libiconv ];

  configureFlags = lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    "ac_cv_func_malloc_0_nonnull=yes"
    "ac_cv_func_realloc_0_nonnull=yes"
  ];

  doCheck = false; # fails 3 of 5 tests with locale errors

  meta = {
    description = "C library to access data on a CDDB server (freedb.org)";
    homepage = "https://libcddb.sourceforge.net/";
    license = lib.licenses.lgpl2Plus;
    mainProgram = "cddb_query";
    platforms = lib.platforms.unix;
  };
})
