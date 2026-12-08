# GHC 6.2.2's runtime system, unregisterised, compiled by cc alone: every C
# file of ghc/rts except the excluded ones, the hand-written .hc files and the
# generated AutoApply.hc, with the flags GHC's Makefiles would pass.
# -std=gnu89 for the 2004 C, and -fno-pie because the chain was verified
# non-PIE.
{
  lib,
  stdenv,
  runCommandCC,
  chainFiles,
  mhs,
  cpphs,
  tree,
  chainMeta,
}:

let
  # genapply compiled by MicroHs; the tarball does not ship its output
  autoApply =
    runCommandCC "ghc-6.2.2-AutoApply.hc"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [
          mhs
          cpphs
        ];
      }
      ''
        cp ${tree}/ghc/utils/genapply/GenApply.hs .
        mhs -XCPP -D__GLASGOW_HASKELL__=622 -DNO_REGS -I${tree}/ghc/utils/genapply \
          -i. -i${chainFiles}/rts/genapply-shim GenApply.hs -ogenapply
        ./genapply > "$out"
      '';
in
stdenv.mkDerivation {
  pname = "ghc-6.2.2-rts";
  version = "6.2.2";

  unpackPhase = ''
    runHook preUnpack

    mkdir ghc
    cp -r ${tree}/ghc/rts ${tree}/ghc/includes ghc/
    chmod -R u+w ghc
    cp ${autoApply} AutoApply.hc

    runHook postUnpack
  '';

  patches =
    # The heap address of the chain's runtime patches on aarch64 and riscv64 too
    lib.optional (
      stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isRiscV64
    ) ./rts-heap-base-aarch64-riscv64.patch
    # and the heap at that address on FreeBSD, where mmap moves the hint
    ++ lib.optional stdenv.hostPlatform.isFreeBSD ./rts-mmap-exact-freebsd.patch;

  # The chain's runtime patches come first
  prePatch = ''
    prependToVar patches ${chainFiles}/rts/patches/*.patch
  '';

  __structuredAttrs = true;
  strictDeps = true;

  buildPhase = ''
    runHook preBuild

    cflags="-std=gnu89 -O -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER -DCOMPILING_RTS
            -D__GLASGOW_HASKELL__=622 -Ighc/includes -Ighc/rts -Ighc/rts/parallel"
    mkdir obj
    for cFile in ghc/rts/*.c ghc/rts/hooks/*.c ghc/rts/parallel/*.c; do
      name=$(basename "$cFile" .c)
      case "$name" in RtsDllMain|SysMan|Vis*) continue ;; esac
      cc -c $cflags "$cFile" -o "obj/$name.o"
    done
    for hcFile in ghc/rts/*.hc ghc/rts/parallel/*.hc AutoApply.hc; do
      cc -c -x c $cflags -include ghc/includes/Stg.h "$hcFile" -o "obj/$(basename "$hcFile" .hc).o"
    done
    ar rcs libHSrts.a obj/*.o

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 libHSrts.a "$out/lib/libHSrts.a"

    runHook postInstall
  '';

  meta = chainMeta // {
    description = "GHC 6.2.2's runtime system for the bootstrap chain";
    license = lib.licenses.bsd3;
  };
}
