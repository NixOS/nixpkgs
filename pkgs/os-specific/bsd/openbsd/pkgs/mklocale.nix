{
  lib,
  stdenv,
  mkDerivation,
  byacc,
  flex,
  compat,
}:

mkDerivation {
  path = "usr.bin/mklocale";
  extraPaths = [
    "lib/libc/locale/runetype.h"
    "lib/libc/include/ctype_private.h"
  ];

  extraNativeBuildInputs = [
    byacc
    flex
  ];

  buildInputs = lib.optional stdenv.hostPlatform.isLinux compat;

  # OpenBSD's private libc headers expect __packed and visibility macros.
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isLinux (toString [
    "-include sys/cdefs.h"
    "-D__BEGIN_HIDDEN_DECLS="
    "-D__END_HIDDEN_DECLS="
  ]);

  meta = {
    description = "Generator for OpenBSD LC_CTYPE locale files";
    license = lib.licenses.bsd3;
    mainProgram = "mklocale";
    platforms = lib.platforms.openbsd ++ lib.platforms.linux;
  };
}
