# GHC 8.4.4 built by GHC 8.0.2: registerised with the native code generator,
# statically linked, without GHCi or profiling (build.mk).  The tarball's
# generated parsers and lexers are used as shipped.
{
  mkGhc,
  ncurses,
  currentGmp,
  ghc802,
}:

mkGhc {
  version = "8.4.4";
  hash = "sha256-ERF3NaWOUHxIHAnz85rloxTp+/SfwxCVKPmep5WQBLI=";
  srcExtension = "xz";
  boot = ghc802;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu11 -w";

  buildInputs = [
    currentGmp
    ncurses
  ];

  enableParallelBuilding = true;
}
