# GHC 8.8.4 built by GHC 8.4.4: registerised with the native code generator,
# GHCi and the threaded runtime system, statically linked, without profiling
# (build.mk).  The tarball's generated parsers and lexers are used as shipped.
{
  mkGhc,
  ncurses,
  currentGmp,
  ghc844,
}:

mkGhc {
  version = "8.8.4";
  hash = "sha256-8FBeOLIjX/nxCQtR9E1sjv03EGjlprtCoqbYtntf/C0=";
  srcExtension = "xz";
  boot = ghc844;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu11 -w";

  buildInputs = [
    currentGmp
    ncurses
  ];

  enableParallelBuilding = true;
}
