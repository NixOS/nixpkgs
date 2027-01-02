# GHC built from source, with no Haskell binary to start from.  Hugs (C) runs
# MicroHs, MicroHs compiles GHC 6.2.2's compiler proper, and that compiler
# then builds GHC 6.2.2's runtime and libraries and compiles itself until its
# output reaches a fixed point.  Each later GHC is built by the one before it
# with its own build system.
#
# The chain, its patches and the reasons for each step come from
# https://github.com/andreabedini/ghc-bootstrap.  The derivations here follow
# that repository's, with Nixpkgs' hugs and microhs in place of its own, and
# read the patches, shims and helper scripts from a pinned copy of it.
{
  lib,
  newScope,
  fetchFromGitHub,
  microhs,
  gmp,
}:

lib.makeScope newScope (self: {
  ghc-bootstrap-src = fetchFromGitHub {
    owner = "andreabedini";
    repo = "ghc-bootstrap";
    rev = "436cc10129a2119a9de1389bcdbdae02fb7ed7fb";
    hash = "sha256-F0y262lyEPmBN8Nt+6evb1SYO2ZQ+eIEndGrB2WwrRM=";
  };

  mhs = microhs;
  # MicroHs's runtime sources, which programs compiled to C are linked with
  mhsRuntime = "${microhs}/lib/mcabal/${microhs.haskellCompilerName}/packages/${microhs.haskellCompilerName}/data/src/runtime";
  inherit (microhs) cpphs;

  # The meta attributes every derivation of the chain shares
  chainMeta = {
    homepage = "https://github.com/andreabedini/ghc-bootstrap";
    maintainers = with lib.maintainers; [ yiyu ];
    platforms = [ "x86_64-linux" ];
    # Hugs does not build with musl
    badPlatforms = lib.systems.inspect.patterns.isMusl;
  };

  happy = self.callPackage ./happy.nix { };
  gmp = self.callPackage ./gmp.nix { };
  # The current GMP, for GHC 8.0.2 and later
  currentGmp = gmp;
  ghc622 = self.callPackage ./6.2.2 { };
  mkGhc = self.callPackage ./make.nix { };
  ghc66 = self.callPackage ./6.6 { };
  ghc6104 = self.callPackage ./6.10.4 { };
  ghc6123 = self.callPackage ./6.12.3 { };
  ghc742 = self.callPackage ./7.4.2 { };
  ghc784 = self.callPackage ./7.8.4 { };
  ghc802 = self.callPackage ./8.0.2 { };
  ghc844 = self.callPackage ./8.4.4 { };
  ghc884 = self.callPackage ./8.8.4 { };
  ghc902 = self.callPackage ./9.0.2 { };
})
