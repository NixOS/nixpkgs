# libraries/base compiled by stage 1, one module at a time in dependency order,
# retrying with -fno-strictness when the MicroHs stack or heap runs out.  The
# five modules the tarball lacks are generated first: GHC/PrimopWrappers.hs by
# genprimopcode and four .hsc files by an hsc2hs compiled with MicroHs.
{
  lib,
  stdenv,
  python3Minimal,
  chainFiles,
  mhs,
  mhsRuntime,
  cpphs,
  tree,
  rts,
  stage1,
  chainMeta,
}:

let
  includes = "${tree}/ghc/includes";

  # ghc/utils/unlit, which the driver runs on .lhs sources
  unlit = stdenv.mkDerivation {
    pname = "ghc-6.2.2-unlit";
    version = "6.2.2";

    dontUnpack = true;

    __structuredAttrs = true;
    strictDeps = true;

    buildPhase = ''
      runHook preBuild

      cc -std=gnu89 -Wno-implicit-int -Wno-implicit-function-declaration \
        -include string.h ${tree}/ghc/utils/unlit/unlit.c -o unlit

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -D unlit "$out/bin/unlit"

      runHook postInstall
    '';

    meta = chainMeta // {
      description = "GHC 6.2.2's unlit, which the compiler runs on literate Haskell sources";
      license = lib.licenses.bsd3;
      mainProgram = "unlit";
    };
  };

  # GHC 6.2.2's hsc2hs compiled by MicroHs.  Main.hs includes
  # ../../includes/config.h, hence the tarball layout.  The C goes through a
  # file of a fixed name, as for genprimopcode in tree.nix.
  hsc2hs = stdenv.mkDerivation {
    pname = "ghc-6.2.2-hsc2hs";
    version = "6.2.2";

    dontUnpack = true;

    __structuredAttrs = true;
    strictDeps = true;

    nativeBuildInputs = [
      mhs
      cpphs
    ];

    buildPhase = ''
      runHook preBuild

      mkdir -p ghc/utils
      sh ${chainFiles}/tools/hsc2hs-src.sh ${tree} ${chainFiles}/hsc2hs/Main.hs.patch ghc/utils/hsc2hs
      ln -s ${includes} ghc/includes
      cd ghc/utils/hsc2hs
      mhs -XCPP -D__GLASGOW_HASKELL__=622 -i. -i${chainFiles}/hsc2hs/shims \
        -i${chainFiles}/shims-h98 Main -ohsc2hs.c
      cc -w -O1 -I${mhsRuntime} -I${mhsRuntime}/unix \
        ${mhsRuntime}/main.c ${mhsRuntime}/eval.c hsc2hs.c -lm -o hsc2hs

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -D hsc2hs "$out/bin/hsc2hs"
      install -Dm644 template-hsc.h "$out/share/template-hsc.h"

      runHook postInstall
    '';

    meta = chainMeta // {
      description = "GHC 6.2.2's hsc2hs compiled by MicroHs";
      license = lib.licenses.bsd3;
      mainProgram = "hsc2hs";
    };
  };
in
stdenv.mkDerivation {
  pname = "ghc-6.2.2-base";
  version = "6.2.2";

  dontUnpack = true;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    python3Minimal
    hsc2hs
  ];

  buildPhase = ''
    runHook preBuild

    ulimit -s unlimited

    topdir="$PWD/topdir"
    mkdir -p libraries "$topdir"
    cp -r ${tree}/libraries/base libraries/base
    chmod -R u+w libraries
    cp ${chainFiles}/base/topdir/package.conf "$topdir/package.conf"
    cp ${chainFiles}/base/topdir/ghc-usage.txt "$topdir/ghc-usage.txt"
    cp ${lib.getExe unlit} "$topdir/unlit"
    ln -s ${includes} "$topdir/includes"
    ln -s ${rts}/lib "$topdir/rts"
    ln -s ../libraries "$topdir/libraries"
    cd libraries/base

    ${lib.getExe tree.genprimopcode} --make-haskell-wrappers \
      < ${tree}/ghc/compiler/prelude/primops.txt > GHC/PrimopWrappers.hs
    # HsBase.h has K&R definitions
    for hscModule in System/CPUTime System/Time System/Posix/Signals Text/Regex/Posix; do
      hsc2hs --template=${hsc2hs}/share/template-hsc.h --cc=cc --ld=cc \
        --cflag=-std=gnu89 --cflag=-D__GLASGOW_HASKELL__=622 -I${includes} \
        -Iinclude -I${includes} -I. "$hscModule.hsc"
    done

    compile() {
      timeout 1800 ${lib.getExe stage1} +RTS -K5M -RTS "-B$topdir" -v1 -C \
        -fglasgow-exts -cpp -Iinclude '-#include' HsBase.h -funbox-strict-fields \
        -package-name base -O "$@" "$sourceFile" > "$log" 2>&1
    }
    mkdir -p ../../logs ../../obj
    sh ${chainFiles}/tools/base-rebuild-order.sh . ${includes} ${chainFiles}/base/after-hsc2hs.txt > "$NIX_BUILD_TOP/base-order.txt"
    # The order comes from the modules' imports, so check that it has every
    # module in the directories libraries/base/Makefile builds
    dirs=$(sed -n '/^ALL_DIRS = /,/[^\\]$/p' Makefile | tr -d '\\' | sed 's/^ALL_DIRS = //')
    for dir in . $dirs; do ls "$dir" | sed -n "s|^\(.*\)\.l\{0,1\}hs$|$dir/\1|p"; done |
      sed 's|^\./||; s|/|.|g' | sort > "$NIX_BUILD_TOP/base-modules.txt"
    sort "$NIX_BUILD_TOP/base-order.txt" | diff - "$NIX_BUILD_TOP/base-modules.txt"
    for module in $(cat "$NIX_BUILD_TOP/base-order.txt"); do
      modulePath=$(echo "$module" | tr . /); log="../../logs/$module.log"
      if [ -f "$modulePath.lhs" ]; then sourceFile="$modulePath.lhs"; else sourceFile="$modulePath.hs"; fi
      status=0; compile || status=$?; note=
      # MicroHs does no strictness analysis, so on a few modules GHC's demand
      # analyser builds up thunks until the MicroHs stack or heap runs out, and
      # -fno-strictness skips that analysis.  Running out exits with status 1,
      # like a compile error, so only the message tells them apart.
      if grep -qE 'ERR: stack overflow|ERR: heap exhausted|stack overflow: use \+RTS' "$log"; then
        status=0; compile -fno-strictness || status=$?; note=" [-fno-strictness]"
      fi
      if [ "$status" != 0 ] || [ ! -f "$modulePath.hc" ] || [ ! -f "$modulePath.hi" ]; then cat "$log"; echo "FAILED: $module"; exit 1; fi
      echo "base $module: OK$note"

      # -fwrapv is mandatory
      cc -c -x c -std=gnu89 -O -fwrapv -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER \
        -D__GLASGOW_HASKELL__=622 -I${includes} -Iinclude -I. -include ${includes}/Stg.h \
        "$modulePath.hc" -o "../../obj/$(echo "$module" | tr . _).o"
    done

    # cbits/*.c without ilxstubs and consUtils, and the Control.Concurrent stub
    cflags="-std=gnu89 -O -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER -DCOMPILING_STDLIB
            -D__GLASGOW_HASKELL__=622 -I${includes} -I${tree}/ghc/rts"
    mkdir ../../cbits
    for cFile in cbits/*.c; do
      name=$(basename "$cFile" .c)
      case "$name" in ilxstubs|consUtils) continue ;; esac
      cc -c $cflags -Iinclude "$cFile" -o "../../cbits/$name.o"
    done
    cc -c $cflags -Iinclude -I. Control/Concurrent_stub.c -o ../../Control_Concurrent_stub.o

    ar rcs ../../libHSbase.a ../../obj/*.o ../../Control_Concurrent_stub.o
    ar rcs ../../libHSbase_cbits.a ../../cbits/*.o
    cd ../..

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 -t "$out/lib" libHSbase.a libHSbase_cbits.a
    cp -r --parents libraries/base "$out"

    runHook postInstall
  '';

  # Stage 2's topdir uses the same unlit
  passthru = { inherit unlit; };

  meta = chainMeta // {
    description = "GHC 6.2.2's base library compiled by stage 1 of the bootstrap";
    license = lib.licenses.bsd3;
  };
}
