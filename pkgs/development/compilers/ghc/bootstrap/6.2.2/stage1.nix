# Stage 1: GHC 6.2.2's compiler proper compiled by MicroHs, with the
# ghc-on-mhs shims first on the search path.  MicroHs writes a combinator file,
# comb2c.py turns it into the C array `mhs -o ghc.c` would write, and cc links
# that with the MicroHs runtime.
{
  lib,
  stdenv,
  python3Minimal,
  ghc-bootstrap-src,
  chainFiles,
  mhs,
  mhsRuntime,
  cpphs,
  tree,
  chainMeta,
}:

stdenv.mkDerivation {
  pname = "ghc-6.2.2-stage1";
  version = "6.2.2";

  dontUnpack = true;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    python3Minimal
    mhs
    cpphs
  ];

  buildPhase = ''
    runHook preBuild

    compilerDir=${tree}/ghc/compiler
    # The defines GHC's driver passes to cpp.  Claiming GHC 4.08 makes
    # HsVersions.h pick the pre-hierarchical module names the shims provide.
    cppDefines="-D__HASKELL__=98 -D__HASKELL1__=5 -D__GLASGOW_HASKELL__=408 -D__HASKELL98__ -D__CONCURRENT_HASKELL__"
    searchPath="-i${chainFiles}/hsboot -i${chainFiles}/shims -i${ghc-bootstrap-src}/common/shims
                -i${chainFiles}/shims-ghc -i${chainFiles}/shims-h98 -i${tree.config}"
    for dir in "$compilerDir"/*/; do searchPath="$searchPath -i''${dir%/}"; done
    searchPath="$searchPath -i$compilerDir -I$compilerDir -I${tree}/ghc/includes"

    ulimit -s unlimited 2>/dev/null || ulimit -s 4000000
    mhs +RTS -K32M -RTS -XCPP $cppDefines -DOMIT_NATIVE_CODEGEN $searchPath Main -oghc.comb
    python3 ${chainFiles}/stage1/comb2c.py ghc.comb ghc-data.c

    # GHC's Haskell is written against wrap-around Int
    mkdir rtconf
    substitute ${mhsRuntime}/unix/config.h rtconf/config.h \
      --replace-fail '#define WANT_OVERFLOW 1' '#define WANT_OVERFLOW 0'
    cc -w -O3 -fno-pie -no-pie -Irtconf -I${mhsRuntime} -I${mhsRuntime}/unix \
      -I${chainFiles}/stage1 -D__MHS__ -include ${chainFiles}/stage1/stubs.h \
      ${mhsRuntime}/main.c ${mhsRuntime}/eval.c ${chainFiles}/stage1/stubs.c \
      ghc-data.c ${chainFiles}/stage1/ffi.c -lm -o ghc

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -D ghc "$out/bin/ghc"
    install -Dm644 ghc.comb "$out/share/ghc.comb"

    runHook postInstall
  '';

  meta = chainMeta // {
    description = "GHC 6.2.2's compiler proper compiled by MicroHs, stage 1 of the bootstrap";
    license = lib.licenses.bsd3;
    mainProgram = "ghc";
  };
}
