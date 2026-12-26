# GHC 6.12.3 built by GHC 6.10.4, the first release of the ghc.mk build
# system and the first registerised GHC of the chain: the native code
# generator, without GHCi or profiling (build.mk).  The tarball's generated
# parsers and lexers are used as shipped.
{
  mkGhc,
  ncurses,
  gmp,
  ghc6104,
}:

mkGhc {
  version = "6.12.3";
  hash = "sha256-bL2+QVAR8sfRXk2FB1jY05P3Bhe4jLMjfSxgK7YOXmg=";
  boot = ghc6104;
  buildMk = ./build.mk;
  configureCFlags = "-std=gnu89 -fpermissive -w";

  patches = [ ./rts-gnuc-visibility.patch ];

  buildInputs = [
    gmp
    ncurses
  ];
}
