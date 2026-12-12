# GMP 6.1.2, the last release before 6.2 made mpz_init lazy.  Newer GMP leaves
# a zero result pointing at a static limb, which GHC before 8.0 treats as a heap
# object that its garbage collector then follows.
{
  lib,
  stdenv,
  fetchurl,
  m4,
  chainMeta,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gmp";
  version = "6.1.2";

  src = fetchurl {
    url = "mirror://gnu/gmp/gmp-${finalAttrs.version}.tar.xz";
    hash = "sha256-h7Vl6JqaaE/k6+7duDmdziWZ+ckEmFTKjA373qDiGRI=";
  };

  patches = [ ./gmp-t-sqrlo-scratch.patch ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ m4 ];

  # The K&R test programs of a 2016 configure fail under C23
  env.CFLAGS = "-O2 -std=gnu11";

  # The build platform from Nixpkgs rather than from GMP's config.guess, which
  # probes the build machine's CPU and on FreeBSD runs /usr/bin/uname, absent
  # in the sandbox
  configurePlatforms = [
    "build"
    "host"
  ];

  configureFlags = [
    # Generic C, so the result does not depend on the build machine's CPU
    "--disable-assembly"
    "--with-pic"
  ];

  enableParallelBuilding = true;

  doCheck = true;

  meta = chainMeta // {
    description = "GNU multiple precision arithmetic library, version 6.1.2 for GHC 6.2.2";
    homepage = "https://gmplib.org/";
    license =
      with lib.licenses;
      OR [
        lgpl3Plus
        gpl2Plus
      ];
  };
})
