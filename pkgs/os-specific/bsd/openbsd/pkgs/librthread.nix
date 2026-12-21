{
  lib,
  mkDerivation,
  libcMinimal,
}:

mkDerivation {
  path = "lib/librthread";

  libcMinimal = true;

  outputs = [
    "out"
    "dev"
  ];

  makeFlags = [ "LIBCSRCDIR=../libc" ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error";

  extraPaths = [
    "lib/libpthread"
    libcMinimal.path
    #"sys"
  ];

  meta = {
    description = "POSIX threads library for OpenBSD";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        bsdOriginal # pthread manual pages
        free # rthread_fork.c has a nonstandard BSD notice
        isc
        publicDomain
      ];
  };
}
