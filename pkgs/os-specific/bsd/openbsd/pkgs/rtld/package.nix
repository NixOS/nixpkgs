{ mkDerivation }:

mkDerivation {
  path = "libexec/ld.so";
  extraPaths = [
    "lib/libc/string"
    "lib/csu/os-note-elf.h"
  ];
  patches = [
    ./ldso-fix-makefile.patch
  ];

  libcMinimal = true;

  env.NIX_CFLAGS_COMPILE = "-Wno-error";

  makeFlags = [ "STACK_PROTECTOR=1" ];

  # -fret-clean requires OpenBSD-specific patches to the compiler.
  postPatch = ''
    substituteInPlace libexec/ld.so/amd64/Makefile.inc --replace-fail '-fret-clean' ""
  '';

  # DESTDIR is overridden in bsdSetupHook, just fixup afterwards
  postInstall = ''
    mv $out/bin $out/libexec
  '';

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "Runtime dynamic linker for OpenBSD";
  };
}
