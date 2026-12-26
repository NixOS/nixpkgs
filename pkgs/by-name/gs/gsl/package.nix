{
  fetchurl,
  fetchpatch,
  lib,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gsl";
  version = "2.9";

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "mirror://gnu/gsl/gsl-${finalAttrs.version}.tar.gz";
    hash = "sha256-mvdM2fLd6C8265urErbFbkCPL2NfVuCxF8spum3Rsx4=";
  };

  preConfigure =
    if
      (lib.versionAtLeast stdenv.hostPlatform.darwinMinVersion "11" && stdenv.hostPlatform.isDarwin)
    then
      ''
        MACOSX_DEPLOYMENT_TARGET=10.16
      ''
    else
      null;

  enableParallelBuilding = true;

  postInstall = ''
    moveToOutput bin/gsl-config "$dev"
  '';

  # do not let -march=skylake to enable FMA (https://lists.gnu.org/archive/html/bug-gsl/2011-11/msg00019.html)
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isx86_64 "-mno-fma";

  doCheck =
    # https://lists.gnu.org/archive/html/bug-gsl/2015-11/msg00012.html
    stdenv.hostPlatform.system != "i686-linux"
    # https://lists.gnu.org/archive/html/bug-gsl/2021-10/msg00001.html
    # https://lists.gnu.org/archive/html/bug-gsl/2025-03/msg00010.html
    && !stdenv.hostPlatform.isBigEndian;

  meta = {
    description = "GNU Scientific Library, a large numerical library";
    homepage = "https://www.gnu.org/software/gsl/";
    license = lib.licenses.gpl3Plus;

    longDescription = ''
      The GNU Scientific Library (GSL) is a numerical library for C
      and C++ programmers.  It is free software under the GNU General
      Public License.

      The library provides a wide range of mathematical routines such
      as random number generators, special functions and least-squares
      fitting.  There are over 1000 functions in total with an
      extensive test suite.
    '';
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ coolcuber ];
  };
})
