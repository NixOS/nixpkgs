# Stage 2: GHC 6.2.2's compiler proper compiled by stage 1 into a native
# compiler.
#
# The source is the pristine tarball, not the patched tree, plus the parsers,
# primop tables, main/Config.hs and ghc/includes the tree regenerated.
# Lexer.hs stays the shipped alex output, whose Addr# tables a native GHC reads.
#
# Stage 1 compiles the modules one by one in dependency order.  Some modules
# crash it at -O and are retried with -fno-strictness, then -O0.
{
  lib,
  stdenv,
  runCommand,
  python3Minimal,
  chainFiles,
  gmp,
  tree,
  rts,
  stage1,
  base,
  chainMeta,
}:

let
  stage1Ghc = lib.getExe stage1;

  src =
    runCommand "ghc-6.2.2-stage2-src"
      {
        __structuredAttrs = true;
        strictDeps = true;
      }
      ''
        mkdir "$out"
        tar xjf ${tree.src} -C "$out" --strip-components=1 \
          ghc-6.2.2/ghc ghc-6.2.2/mk ghc-6.2.2/libraries/base ghc-6.2.2/libraries/haskell98
        chmod -R u+w "$out"
        compilerDir="$out/ghc/compiler"
        cp -r --no-preserve=mode ${tree.parsers}/. "$compilerDir/"
        cp ${tree.primops}/primops.txt "$compilerDir/prelude/"
        cp ${tree.primops}/primop-*.hs-incl "$compilerDir/"
        substitute ${tree.config}/Config.hs "$compilerDir/main/Config.hs" \
          --replace-fail 'cBooterVersion        = "4.08.2"' 'cBooterVersion        = "6.2.2"'
        rm -r "$out/ghc/includes"
        cp -r --no-preserve=mode ${tree}/ghc/includes "$out/ghc/includes"
      '';

  # The modules of the compiler proper in dependency order, from their imports
  order =
    runCommand "ghc-6.2.2-stage2-order"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [ python3Minimal ];
      }
      ''
        python3 ${chainFiles}/tools/make-order.py ${src}/ghc/compiler > "$out"
      '';

  # An installed layout for the compiler's -B flag.  The argument is the
  # directory holding haskell98's .hi files and libHShaskell98.a.
  mkTopdir = haskell98Dir: ''
    mkdir -p topdir/libraries
    cp ${chainFiles}/stage2/topdir/package.conf topdir/package.conf
    cp ${chainFiles}/stage2/topdir/ghc-usage.txt topdir/ghc-usage.txt
    cp ${lib.getExe base.unlit} topdir/unlit
    ln -s ${src}/ghc/includes topdir/includes
    ln -s ${rts}/lib topdir/rts
    ln -s ${base}/libraries/base topdir/libraries/base
    ln -s ${base}/lib topdir/libraries/base-lib
    ln -s ${haskell98Dir} topdir/libraries/haskell98
  '';

  haskell98 = stdenv.mkDerivation {
    pname = "ghc-6.2.2-haskell98";
    version = "6.2.2";

    dontUnpack = true;

    __structuredAttrs = true;
    strictDeps = true;

    buildPhase = ''
      runHook preBuild

      ulimit -s unlimited
      cp -r --no-preserve=mode ${src}/libraries/haskell98 haskell98
      ${mkTopdir "\"$PWD/haskell98\""}
      cd haskell98
      for module in Ix Array Bits CError CForeign CPUTime CString CTypes Char Complex \
                    Directory ForeignPtr IO Int List Locale MarshalAlloc MarshalArray \
                    MarshalError MarshalUtils Maybe Monad Ptr Random Ratio StablePtr \
                    Storable System Time Word; do
        (ulimit -v 8000000; timeout 1800 ${stage1Ghc} +RTS -K20M -RTS "-B$NIX_BUILD_TOP/topdir" \
           -v1 -C -O -package-name haskell98 -package base "$module.hs") > "$module.log" 2>&1 \
          || { cat "$module.log"; echo "FAILED: $module"; exit 1; }
        cc -c -x c -std=gnu89 -O -fwrapv -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER \
          -D__GLASGOW_HASKELL__=602 -I${src}/ghc/includes -I${src}/libraries/base/include \
          -include ${src}/ghc/includes/Stg.h "$module.hc" -o "$module.o"
        echo "haskell98 $module: OK"
      done
      ar rcs libHShaskell98.a *.o

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -Dm644 -t "$out" *.hi *.hc libHShaskell98.a

      runHook postInstall
    '';

    meta = chainMeta // {
      description = "GHC 6.2.2's haskell98 library compiled by stage 1 of the bootstrap";
      license = lib.licenses.bsd3;
    };
  };

  # Compiles every module of `order` to .hi and .hc.  The defaults are stage
  # 2's; stages 3 to 5 pass a native compiler, without the fix-ups for what the
  # MicroHs runtime cannot read and without stage 1's per-module flags.
  mkHc =
    {
      stage ? "stage2",
      ghc ? stage1Ghc,
      fixups ? true,
      flags ? "${chainFiles}/stage2/flags.tsv",
      modTimeout ? 3600,
    }:
    stdenv.mkDerivation {
      pname = "ghc-6.2.2-${stage}-hc";
      version = "6.2.2";

      dontUnpack = true;

      __structuredAttrs = true;
      strictDeps = true;

      buildPhase = ''
        runHook preBuild

        ulimit -s unlimited
        ${mkTopdir haskell98}
        topdir="$PWD/topdir"; outDir="$PWD/${stage}"
        mkdir -p ${stage} logs
        cp -r --no-preserve=mode ${src}/ghc src
        compilerSrc="$PWD/src/compiler"
        ${lib.optionalString fixups ''fixupsDir="$PWD/fixups"; sh ${chainFiles}/tools/make-fixups.sh "$compilerSrc" ${chainFiles}/stage2/fixups "$fixupsDir"''}
        importDirs=
        for dir in utils basicTypes types hsSyn prelude rename typecheck deSugar coreSyn \
                   specialise simplCore stranal stgSyn simplStg codeGen absCSyn main \
                   profiling parser cprAnalysis compMan ndpFlatten; do
          mkdir -p "$outDir/$dir"; importDirs="$importDirs -i$outDir/$dir"
          for bootFile in "$compilerSrc/$dir"/*.hi-boot*; do [ -f "$bootFile" ] && ln -s "$bootFile" "$outDir/$dir/"; done
        done
        moduleFlags() {
          case "$1" in
            utils/Binary.hs) echo "-funbox-strict-fields -O" ;;
            main/ParsePkgConf.hs|parser/Parser.hs) echo "-fno-warn-incomplete-patterns" ;;
            parser/Lexer.hs) echo "-funbox-strict-fields" ;;
            main/BinIface.hs|utils/FastMutInt.lhs) echo "-O" ;;
            compMan/CompManager.lhs|main/CmdLineOpts.lhs|main/DriverFlags.hs|main/DriverMkDepend.hs|main/DriverPipeline.hs|main/DriverState.hs|main/DriverUtil.hs|main/Finder.lhs|main/SysTools.lhs) echo "-fno-cse" ;;
            prelude/PrimOp.lhs) echo "-no-recomp" ;;
          esac
        }
        attempt() {
          rm -f "$hcFile" "$hiFile"
          # Only a compile with a fallback has a time limit
          case "$1" in -O0|-Onot) timeLimit=0 ;; *) timeLimit=${toString modTimeout} ;; esac
          ( cd "$compilerSrc"; ulimit -v 8000000
            timeout "$timeLimit" ${ghc} +RTS -K50M -RTS "-B$topdir" -v1 -C \
              -cpp -fglasgow-exts -I. -IcodeGen -InativeGen -Iparser -DOMIT_NATIVE_CODEGEN \
              '-#include' '"hschooks.h"' -recomp $importDirs $1 $extraFlags -o "$hcFile" -ohi "$hiFile" "$sourceFile" ) < /dev/null > "$log" 2>&1
        }
        retryable() {
          [ "$1" = 124 ] || [ "$1" = 137 ] || [ "$1" = 134 ] || [ "$1" = 139 ] || \
            grep -q -e 'ERR:' -e panic -e impossible -e exhausted -e 'stack overflow' \
                    -e Killed -e Segmentation -e 'out of memory' "$log"
        }
        while read -r module path; do
          dir=$(dirname "$path"); hcFile="$outDir/$dir/$module.hc"; hiFile="$outDir/$dir/$module.hi"; log="$PWD/logs/$module.log"
          extraFlags=$(moduleFlags "$path")
          sourceFile="$path"${lib.optionalString fixups ''; [ -f "$fixupsDir/$path" ] && sourceFile="$fixupsDir/$path"''}
          case "$path" in parser/Parser.hs) optFlags=-Onot ;; *) optFlags=-O ;; esac
          seedFlags=$(awk -F'\t' -v m="$module" '$1==m {print $2}' ${flags} | tail -1)
          case "$seedFlags" in *-fno-strictness*) optFlags="-O -fno-strictness" ;; -O0) optFlags=-O0 ;; esac
          status=0; attempt "$optFlags" || status=$?
          if [ "$status" != 0 ] && retryable "$status"; then
            case "$optFlags" in -O0|-Onot) ;; *)
              case "$optFlags" in *-fno-strictness*) ;; *) optFlags="$optFlags -fno-strictness"; status=0; attempt "$optFlags" || status=$? ;; esac
              if [ "$status" != 0 ] && retryable "$status"; then optFlags=-O0; status=0; attempt "$optFlags" || status=$?; fi ;;
            esac
          fi
          if [ "$status" != 0 ] || [ ! -f "$hcFile" ] || [ ! -f "$hiFile" ]; then cat "$log"; echo "FAILED: $module"; exit 1; fi
          echo "${stage} $module: OK ($optFlags)"
        done < ${order}

        runHook postBuild
      '';

      # The .hi-boot links point into the build directory
      installPhase = ''
        runHook preInstall

        find ${stage} -type l -delete
        mkdir "$out"
        cp -r ${stage} "$out/"

        runHook postInstall
      '';

      meta = chainMeta // {
        description = "GHC 6.2.2's compiler proper compiled to C for ${stage}";
        license = lib.licenses.bsd3;
      };
    };

  # Compiles the .hc files of `hc` with cc and links the compiler
  linked =
    {
      stage,
      hc,
      passthru ? { },
    }:
    stdenv.mkDerivation {
      pname = "ghc-6.2.2-${stage}";
      version = "6.2.2";

      dontUnpack = true;

      __structuredAttrs = true;
      strictDeps = true;

      buildInputs = [ gmp ];

      buildPhase = ''
        runHook preBuild

        ulimit -s unlimited
        compilerDir=${src}/ghc/compiler
        cflags="-std=gnu89 -O -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER -D__GLASGOW_HASKELL__=602
                -I${src}/ghc/includes -I$compilerDir/parser -I$compilerDir -I${src}/libraries/base/include"
        mkdir obj
        for hcFile in $(cd ${hc}/${stage} && find . -name '*.hc' | sort); do
          cc -c -x c $cflags -fwrapv -include ${src}/ghc/includes/Stg.h \
            "${hc}/${stage}/$hcFile" -o "obj/$(echo "''${hcFile#./}" | tr / _ | sed 's/\.hc$//').o"
        done
        cc -c $cflags "$compilerDir/parser/hschooks.c" -o obj/c_hschooks.o
        cc -c $cflags "$compilerDir/cbits/rawSystem.c" -o obj/c_rawSystem.o

        # The -u symbols of the rts package's extra_ld_opts
        undefinedSymbols=$(grep -o '"-u", "[A-Za-z_0-9]*"' ${chainFiles}/stage2/topdir/package.conf | sed 's/"-u", "\(.*\)"/-u \1/')
        cc -no-pie -o ghc obj/*.o -L${haskell98} -L${base}/lib -L${rts}/lib \
          -lHShaskell98 -lHSbase -lHSbase_cbits -lHSrts -lm -lgmp -ldl $undefinedSymbols

        ${mkTopdir haskell98}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        install -D ghc "$out/bin/ghc"
        cp -r topdir "$out/topdir"

        runHook postInstall
      '';

      passthru = passthru // {
        inherit hc;
      };

      meta = chainMeta // {
        description = "GHC 6.2.2's compiler proper linked from its ${stage} C";
        license = lib.licenses.bsd3;
        mainProgram = "ghc";
      };
    };
in
linked {
  stage = "stage2";
  hc = mkHc { };
  passthru = {
    inherit
      src
      haskell98
      mkHc
      linked
      ;
  };
}
