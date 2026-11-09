{ pkgs, haskellLib }:

self: super:

with haskellLib;

let
  inherit (pkgs) lib;

  warnAfterVersion =
    ver: pkg:
    lib.warnIf (lib.versionOlder ver
      super.${pkg.pname}.version
    ) "override for haskell.packages.ghc910.${pkg.pname} may no longer be needed" pkg;

in

{
  # Disable GHC core libraries
  array = null;
  base = null;
  binary = null;
  bytestring = null;
  Cabal = null;
  Cabal-syntax = null;
  containers = null;
  deepseq = null;
  directory = null;
  exceptions = null;
  filepath = null;
  ghc-bignum = null;
  ghc-boot = null;
  ghc-boot-th = null;
  ghc-compact = null;
  ghc-experimental = null;
  ghc-heap = null;
  ghc-internal = null;
  ghc-platform = null;
  ghc-prim = null;
  ghc-toolchain = null;
  ghci = null;
  haskeline = null;
  hpc = null;
  integer-gmp = null;
  mtl = null;
  os-string = null;
  parsec = null;
  pretty = null;
  process = null;
  rts = null;
  semaphore-compat = null;
  stm = null;
  system-cxx-std-lib = null;
  template-haskell = null;
  # GHC only builds terminfo if it is a native compiler
  terminfo =
    if pkgs.stdenv.hostPlatform == pkgs.stdenv.buildPlatform then
      null
    else
      doDistribute self.terminfo_0_4_1_7;
  text = null;
  time = null;
  transformers = null;
  unix = null;
  xhtml = null;
  Win32 = null;

  # Become core packages in GHC >= 9.12
  file-io = doDistribute self.file-io_0_2_0;
  haddock-api = markBroken self.haddock-api_2_29_1; # no compatible release available
  haddock-library = doJailbreak (doDistribute self.haddock-library_1_11_0);

  ghc-exactprint = doDistribute self.ghc-exactprint_1_10_0_0;

  # Each LiquidHaskell release supports only one GHC major version
  liquid-fixpoint = doDistribute self.liquid-fixpoint_0_9_6_3_2;
  # LiquidHaskell 0.9.10 turns itself off when a library is compiled with -haddock
  liquid-parallel = overrideCabal (drv: {
    doHaddockInterfaces = false;
  }) super.liquid-parallel;
  liquid-prelude = overrideCabal (drv: {
    doHaddockInterfaces = false;
  }) (doDistribute self.liquid-prelude_0_9_10_1_2);
  # liquid-vector 0.13.1.0.2 needs liquidhaskell >= 0.9.12.2.1, and LiquidHaskell 0.9.10
  # can't parse its specs
  liquid-vector = markBroken super.liquid-vector;
  liquidhaskell = doDistribute self.liquidhaskell_0_9_10_1_2;
  liquidhaskell-boot = doDistribute self.liquidhaskell-boot_0_9_10_1_2;

  # “Unfortunately we are unable to support GHC 9.10.”
  apply-refact = dontDistribute (markBroken super.apply-refact);

  # since expression is generated for 9.12, ghc-lib dep needs to be added manually
  ghc-tags = doDistribute (addBuildDepends [ self.ghc-lib ] super.ghc-tags);

  #
  # Version upgrades
  #

  # Upgrade to accommodate new core library versions, where the authors have
  # already made the relevant changes.

  #
  # Jailbreaks
  #
  floskell = doJailbreak super.floskell; # base <4.20
  tree-sitter = doJailbreak super.tree-sitter; # containers <0.7, filepath <1.5

  #
  # Test suite issues
  #
  monad-dijkstra = dontCheck super.monad-dijkstra; # needs hlint 3.10

  # Workaround https://github.com/haskell/haskell-language-server/issues/4674
  haskell-language-server = lib.pipe super.haskell-language-server [
    (disableCabalFlag "hlint")
    (addBuildDepends [
      self.stan
      self.trial
    ])
    (
      hls:
      hls.override {
        apply-refact = null;
        hlint = null;
        refact = null;
      }
    )
  ];

  # test-suite uses MultilineStrings, which is only available in GHC 9.12+
  cabal-add = dontCheck super.cabal-add;
}
