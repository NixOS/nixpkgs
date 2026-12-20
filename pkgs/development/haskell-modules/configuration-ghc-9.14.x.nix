{ pkgs, haskellLib }:

self: super:

let
  inherit (pkgs) lib;

  warnAfterVersion =
    ver: pkg:
    lib.warnIf (lib.versionOlder ver
      super.${pkg.pname}.version
    ) "override for haskell.packages.ghc914.${pkg.pname} may no longer be needed" pkg;

in

with haskellLib;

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
  file-io = null;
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
  haddock-api = null;
  haddock-library = null;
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
  template-haskell-lift = null;
  template-haskell-quasiquoter = null;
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

  #
  # Only support GHC 9.14
  #

  scrod = doDistribute (unmarkBroken super.scrod);

  # haskell-debugger only works with ghc 9.14+
  haskell-debugger-view = doDistribute (unmarkBroken super.haskell-debugger-view);
  haskell-debugger = doDistribute (doJailbreak super.haskell-debugger); # hie-bios < 0.18, random >=1.3.1

  #
  # Version upgrades
  #

  ghc-exactprint = doDistribute (
    addBuildDepends
      [
        # cabal2nix drops conditional block: impl (ghc >= 9.14)
        self.containers
        self.Diff
        self.directory
        self.filepath
        self.ghc-paths
        self.silently
        self.syb
        self.HUnit
      ]
      (
        overrideCabal (drv: {
          version = "1.14.4.0";
          sha256 = "0s504pwqd5h488v9gp5sfwk0y0r89myr83vlmcs8cjhbnq5hkfb4";
        }) super.ghc-exactprint_1_14_4_0
      )
  );
  ghc-lib = doDistribute self.ghc-lib_9_14_1_20251220;
  ghc-lib-parser = doDistribute self.ghc-lib-parser_9_14_1_20251220;
  ghc-lib-parser-ex = doDistribute self.ghc-lib-parser-ex_9_14_2_0;

  # hlint does not support GHC 9.14 yet, it requires ghc-lib-parser 9.12
  # https://github.com/ndmitchell/hlint/issues/1672
  hlint = markBroken super.hlint;

  # hoogle only needs the hackage-revdeps library, which works with the
  # Cabal bundled with GHC. Its executables depend on cabal-install 3.18,
  # which uses a newer process than optparse-applicative, so drop them.
  hoogle = super.hoogle.override {
    hackage-revdeps = overrideCabal (drv: {
      isExecutable = false;
      executableHaskellDepends = [ ];
      postPatch = drv.postPatch or "" + ''
        sed -i '/^executable /,$d' hackage-revdeps.cabal
      '';
    }) super.hackage-revdeps;
  };

  ormolu = doDistribute self.ormolu_0_9_0_0;
  fourmolu = doDistribute self.fourmolu_0_21_1_0;

  # With containers 0.8, Data.Sequence and Data.Foldable both export toList.
  skeletest = overrideCabal (drv: {
    postPatch = drv.postPatch or "" + ''
      substituteInPlace src/Skeletest/Internal/{CLI,Snapshot,Spec/Tree}.hs \
        --replace-fail 'import Data.Sequence qualified as Seq' \
          'import Data.Sequence qualified as Seq hiding (toList)'
    '';
  }) super.skeletest;

  inherit
    (
      let
        hls_overlay = lself: lsuper: {
          # Override the Cabal 3.14 pins from configuration-common.nix, which
          # don't support GHC 9.14. Use the bundled Cabal 3.16, which ormolu
          # and fourmolu require.
          Cabal-syntax = null;
          Cabal = null;
          # No cabal-install for GHC 9.14.2 builds with Cabal 3.16 (3.16 rejects
          # the bundled semaphore-compat 2.0.1, 3.18 needs Cabal 3.18). HLS only
          # needs the cabal-add library, so drop the executable and its tests,
          # which are the only parts that depend on cabal-install.
          cabal-install = null;
          cabal-add = overrideCabal (drv: {
            isExecutable = false;
            executableHaskellDepends = [ ];
            doCheck = false;
            postPatch = drv.postPatch or "" + ''
              sed -i '/^executable /,$d' cabal-add.cabal
            '';
          }) lsuper.cabal-add;
          # hlint does not support GHC 9.14, yet:
          # https://github.com/ndmitchell/hlint/issues/1672
          apply-refact = null;
          hlint = null;
          refact = null;
          # stylish-haskell does not support GHC 9.14, yet:
          # https://github.com/haskell/haskell-language-server/blob/5ce2a847d255ce6f420da49771711a89eee78541/haskell-language-server.cabal#L1544-L1546
          stylish-haskell = null;
        };
      in
      lib.mapAttrs (_: pkg: doDistribute (pkg.overrideScope hls_overlay)) {
        ghcide = appendPatches [
          # Support GHC 9.14.2
          # https://github.com/haskell/haskell-language-server/pull/5045
          (pkgs.fetchpatch {
            name = "ghcide-ghc-9.14.2-1.patch";
            url = "https://github.com/haskell/haskell-language-server/commit/2e2e62ec6540c6502e3978454bc58fab78c7be0b.patch";
            relative = "ghcide";
            hash = "sha256-IVkJZFPem/Ert5c1L9ssD2Zx9NS5EkjTCdGE4V3QnP8=";
          })
          (pkgs.fetchpatch {
            name = "ghcide-ghc-9.14.2-2.patch";
            url = "https://github.com/haskell/haskell-language-server/commit/35622ace961823626e7433abf1bb58b1c966f823.patch";
            relative = "ghcide";
            hash = "sha256-HY5aokYB5/dimC5CyrHR51xwyocONeO1RAqeS0fe7ps=";
          })
        ] super.ghcide;
        haskell-language-server = lib.pipe super.haskell-language-server [
          (disableCabalFlag "hlint")
          (disableCabalFlag "stylishHaskell")
          (appendPatch (
            pkgs.fetchpatch {
              # https://github.com/haskell/haskell-language-server/pull/5103
              name = "hls-support-fourmolu-0.21.patch";
              url = "https://github.com/haskell/haskell-language-server/commit/bf23e472f2290d4eb136b44930f303c9159fc907.patch";
              hash = "sha256-6JLQ/P+fBsgZFYUlvAfru+Urv+g+iuWrPqm8d/0a7gg=";
            }
          ))
        ];
        hls-plugin-api = super.hls-plugin-api;
      }
    )
    ghcide
    haskell-language-server
    hls-plugin-api
    ;

  #
  # Jailbreaks
  #

  # https://github.com/maoe/ghc-trace-events/pull/17
  ghc-trace-events = doJailbreak super.ghc-trace-events; # base < 4.22
  # HLS, for some reason, decided to remove the hie-compat library from its tree
  # in https://github.com/haskell/haskell-language-server/pull/4613
  # even though hiedb (a dependency of HLS) unconditionally depends on it
  # for all GHC versions. As a result, no one has updated the base bound
  # of hie-compat to allow building it with GHC 9.14 neither in tree
  # (which no longer exists) nor on Hackage. Instead, HLS is updating their
  # cabal.project: https://github.com/haskell/haskell-language-server/blob/a4cfaa80ca94beded6f01547a161b37be7b33558/cabal.project#L78
  hie-compat = doJailbreak super.hie-compat; # base < 4.22

  # Too strict bound on containers in test suite
  # https://github.com/jaspervdj/blaze-markup/issues/69
  blaze-markup = doJailbreak super.blaze-markup;
  # https://github.com/jaspervdj/blaze-html/issues/151
  blaze-html = doJailbreak super.blaze-html;

  # 2026-09-05: base <4.22
  # https://github.com/mitchellwrosen/tasty-hspec/pull/38
  tasty-hspec = doJailbreak super.tasty-hspec;

  # 2026-09-05: containers <0.8
  # https://github.com/obsidiansystems/dependent-map/issues/59
  dependent-map = doJailbreak super.dependent-map;

  # 2026-11-15: base <4.22, containers <0.8
  cabal-plan = doJailbreak super.cabal-plan;

  # 2026-11-15: containers <0.8
  glib = doJailbreak super.glib;

  # 2026-11-15: containers <0.8
  pango = doJailbreak super.pango;

  # timezone-series defines FormatTime and ParseTime instances, which is no
  # longer possible since time 1.15 hides Data.Time.Format.Internal.
  # https://github.com/haskell/time/issues/297
  # https://github.com/ygale/timezone-series/issues/41
  xmobar = lib.pipe super.xmobar [
    (
      pkg:
      pkg.override {
        timezone-olson = null;
        timezone-series = null;
      }
    )
    (disableCabalFlag "with_datezone")
    doJailbreak # 2026-11-15: base <4.22
  ];

  # 2026-12-20: allow containers 0.8
  # https://github.com/sdiehl/repline/issues/52
  repline = doJailbreak super.repline;

  # 2026-12-20: allow containers 0.8
  # upstream repo has been inactive for 8 years
  wizards = doJailbreak super.wizards;

  # 2026-12-20: allow template-haskell 2.24
  # https://github.com/obsidiansystems/dependent-sum-template/pull/15
  dependent-sum-template = doJailbreak super.dependent-sum-template;

  # 2026-12-20: allow base 4.22
  # https://github.com/obsidiansystems/dependent-sum-template/pull/15
  dependent-sum-aeson-orphans = doJailbreak super.dependent-sum-aeson-orphans;

  # 2026-12-20: allow base 4.22
  # https://github.com/obsidiansystems/dependent-monoidal-map/issues/11
  dependent-monoidal-map = doJailbreak super.dependent-monoidal-map;

  # 2026-12-20: allow containers 0.8
  # https://github.com/chessai/patience/pull/5
  patience = doJailbreak super.patience;

  # 2026-12-20: allow base 4.22 & containers 0.8
  # https://github.com/protolude/protolude/pull/153
  protolude = doJailbreak super.protolude;

  # 2026-12-20: allow base 4.22
  # https://github.com/typeclasses/monads-tf/pull/3
  monads-tf = doJailbreak super.monads-tf;

  # 2026-12-20: allow options 4.22 & containers 0.8
  # https://github.com/typeclasses/options/pull/2
  options = doJailbreak super.options;

  dhall = appendPatches [
    (pkgs.fetchpatch {
      name = "allow-template-haskell-2.24-and-time-1.15";
      url = "https://github.com/dhall-lang/dhall-haskell/commit/f741afffafc3131cc5a8dd896749c35ed49bfd0a.patch";
      relative = "dhall";
      hash = "sha256-QOCjKUN0OaP+SseTHgYLmesVRVMP9I81/Q9zZJYqgPA=";
    })
  ] super.dhall;

  # 2026-12-20: allow base 4.22 & template-haskell 2.24
  # Upstream unmaintained according to https://github.com/typeclasses/chell/issues/5#issuecomment-3152262118
  chell = doJailbreak super.chell;

  # 2026-12-20: allow base 4.22
  botan-bindings = warnAfterVersion "0.3.0.0" (doJailbreak super.botan-bindings);
  botan-low = warnAfterVersion "0.2.0.1" (doJailbreak super.botan-low);

  #
  # Test suite issues
  #

  # Fails to compile with GHC 9.14 https://github.com/snoyberg/mono-traversable/pull/261
  mono-traversable = dontCheck super.mono-traversable;
  # doctests broke with GHC 9.14, something to do with error messages
  # https://github.com/kcsongor/generic-lens/issues/174
  generic-lens = overrideCabal {
    testTargets = [
      "generic-lens-bifunctor"
      "inspection-tests"
      "generic-lens-syb-tree"
    ];
  } super.generic-lens;
}
