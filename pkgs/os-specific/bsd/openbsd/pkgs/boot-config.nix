{
  lib,
  mkDerivation,
  flex,
  byacc,
  compat,
}:
mkDerivation {
  path = "usr.sbin/config";

  extraNativeBuildInputs = [
    flex
    byacc
  ];

  buildInputs = [ compat ];

  # Only the kernel configuration generator is needed during bootstrap.
  postPatch = ''
    substituteInPlace usr.sbin/config/Makefile \
      --replace-fail "ukc.c misc.c ukcutil.c cmd.c" "misc.c" \
      --replace-fail "SRCS+=  exec_elf.c" ""
  '';

  makeFlags = [
    "CPPFLAGS=-DMAKE_BOOTSTRAP"
    "LDADD="
  ];

  meta = {
    description = "Generate kernel build directories for OpenBSD";
    mainProgram = "config";
    platforms = lib.platforms.linux;
  };
}
