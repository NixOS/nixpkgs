# GHC 6.2.2, the first GHC with an x86-64 port (unregisterised, via C).  On
# aarch64 and riscv64 Linux, which 6.2.2 predates, its configure gets platform
# entries and its runtime the heap address it has on x86-64; the unregisterised
# build is otherwise the same.
#
# Stage 1 is the compiler proper compiled by MicroHs.  It runs on the MicroHs
# runtime, about twenty times slower than a native compiler, so it compiles
# base and haskell98 and then the compiler again module by module (stage 2,
# native).  The runtime system is compiled with gcc alone.  Stages 3 to 5
# recompile the compiler with the stage before, and stage 5's C output must be
# identical to stage 4's (passthru.tests.fixpoint).  Finally GHC 6.2.2's own
# configure and make build the installed compiler, with stage 3 as the
# bootstrapping compiler.
{
  lib,
  newScope,
  runCommandCC,
  ghc-bootstrap-src,
  happy,
  gmp,
}:

let
  stages = lib.makeScope newScope (self: {
    # The patches, shims and helper scripts of the chain's 6.2.2 steps
    chainFiles = "${ghc-bootstrap-src}/ghc622";

    tree = self.callPackage ./tree.nix { };
    rts = self.callPackage ./rts.nix { };
    stage1 = self.callPackage ./stage1.nix { };
    base = self.callPackage ./base.nix { };
    stage2 = self.callPackage ./stage2.nix { };
    stage3 = self.callPackage ./native.nix {
      stage = 3;
      compiler = self.stage2;
    };
    stage4 = self.callPackage ./native.nix {
      stage = 4;
      compiler = self.stage3;
    };
    stage5 = self.callPackage ./native.nix {
      stage = 5;
      compiler = self.stage4;
      link = false;
    };
    fixpoint = self.callPackage ./fixpoint.nix { };
    boot = self.callPackage ./boot.nix { };
    inst = self.callPackage ./inst.nix { };
  });

  # Compiles and runs a test program with the installed compiler and the default
  # cc-wrapper settings
  testProgram =
    name: script:
    runCommandCC "ghc-6.2.2-test-${name}" {
      __structuredAttrs = true;
      strictDeps = true;
      nativeBuildInputs = [ ghc ];
    } script;

  ghc = stages.inst.overrideAttrs (old: {
    passthru = old.passthru or { } // {
      inherit (stages)
        tree
        rts
        stage1
        base
        stage2
        stage3
        stage4
        stage5
        fixpoint
        boot
        ;
      inherit happy gmp;
      tests = {
        inherit (stages) fixpoint;
        hello = testProgram "hello" ''
          cp ${ghc-bootstrap-src}/ghc622/test/Hello.hs ${ghc-bootstrap-src}/common/test/GmpZero.hs .
          ghc -v0 --make Hello.hs -o hello
          ./hello
          # Zero Integers kept live across garbage collections, which GMP 6.2
          # and later break
          ghc -v0 -O --make GmpZero.hs -o gmp-zero
          [ "$(./gmp-zero)" = "(2400000,0)" ]
          touch "$out"
        '';
        # System.Posix.Process links against libraries/unix's C code
        fork = testProgram "fork" ''
          cat > Fork.hs <<'EOF'
          import System.Posix.Process
          main = forkProcess (return ()) >>= getProcessStatus True False >>= print
          EOF
          ghc -v0 -package unix --make Fork.hs -o fork
          [ "$(./fork)" = "Just (Exited ExitSuccess)" ]
          touch "$out"
        '';
        # The compacting collector on every major collection
        # (rts-compact-x86_64.patch)
        compact = testProgram "compact" ''
          echo 'main = let xs = [1 .. 300000 :: Int] in print (length xs, sum xs)' > Compact.hs
          ghc -v0 --make Compact.hs -o compact
          [ "$(./compact +RTS -c -K64m -RTS)" = "(300000,45000150000)" ]
          touch "$out"
        '';
      };
    };
  });
in
ghc
