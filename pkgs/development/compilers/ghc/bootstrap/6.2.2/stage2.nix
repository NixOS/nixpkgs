# Stage 2: GHC 6.2.2's compiler proper compiled by stage 1 into a native
# compiler.
#
# The source is the pristine tarball, not the patched tree, plus the parsers,
# primop tables, main/Config.hs and ghc/includes the tree regenerated, and
# clang-cpp.patch, as for the tree.
# Lexer.hs stays the shipped alex output, whose Addr# tables a native GHC reads.
#
# Stage 1 compiles the modules one by one in dependency order, all with
# -fno-strictness: MicroHs does no strictness analysis, so on some modules
# GHC's demand analyser builds up thunks until the MicroHs stack or heap runs
# out.  Stages 3 to 5 compile at plain -O.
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

  # parser/Ctype.lhs gets its Latin-1 comments spelled in ASCII, since stage 1
  # reads source as UTF-8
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
        patch -d "$out" -p1 < ${./clang-cpp.patch}
        compilerDir="$out/ghc/compiler"
        cp -r --no-preserve=mode ${tree.parsers}/. "$compilerDir/"
        cp ${tree.primops}/primops.txt "$compilerDir/prelude/"
        cp ${tree.primops}/primop-*.hs-incl "$compilerDir/"
        substitute ${tree.config}/Config.hs "$compilerDir/main/Config.hs" \
          --replace-fail 'cBooterVersion        = "4.08.2"' 'cBooterVersion        = "6.2.2"'
        patch -d "$compilerDir" -p1 < ${chainFiles}/stage2/fixups/parser/Ctype.lhs.patch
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

    inherit src;
    sourceRoot = "${src.name}/libraries/haskell98";

    postUnpack = mkTopdir "\"$PWD/$sourceRoot\"";

    __structuredAttrs = true;
    strictDeps = true;

    buildPhase = ''
      runHook preBuild

      ulimit -s hard
      # Dependency order, from the modules' imports of each other
      for file in *.hs; do
        module=''${file%.hs}
        echo "$module $module"
        for dependency in $(sed -n 's/^import *\([A-Z][A-Za-z.]*\).*/\1/p' "$file"); do
          if [ -f "$dependency.hs" ]; then echo "$dependency $module"; fi
        done
      done | tsort > order
      for module in $(cat order); do
        ${stage1Ghc} +RTS -K20M -RTS "-B$NIX_BUILD_TOP/topdir" -v1 -C -O \
          -package-name haskell98 -package base "$module.hs"
        cc -c -x c -std=gnu89 -O -fwrapv -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER \
          -D__GLASGOW_HASKELL__=602 -I${src}/ghc/includes -I${src}/libraries/base/include \
          -include ${src}/ghc/includes/Stg.h "$module.hc" -o "$module.o"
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
  # 2's; stages 3 to 5 pass a native compiler and plain -O.
  mkHc =
    {
      stage ? "stage2",
      ghc ? stage1Ghc,
      optFlags ? "-O -fno-strictness",
    }:
    stdenv.mkDerivation {
      pname = "ghc-6.2.2-${stage}-hc";
      version = "6.2.2";

      inherit src;
      sourceRoot = "${src.name}/ghc/compiler";

      postUnpack = mkTopdir haskell98;

      __structuredAttrs = true;
      strictDeps = true;

      buildPhase = ''
        runHook preBuild

        ulimit -s hard
        # The output directories, with the .hi-boot files beside the .hi files
        importDirs=
        for dir in $(cut -f2 ${order} | sed 's|/[^/]*$||' | sort -u); do
          mkdir -p "${stage}/$dir"; importDirs="$importDirs -i${stage}/$dir"
          for bootFile in "$dir"/*.hi-boot*; do [ -f "$bootFile" ] && ln -s "$PWD/$bootFile" "${stage}/$dir/"; done
        done
        # The per-module options of ghc/compiler/Makefile
        moduleFlags() {
          case "$1" in
            # Binary and BinIface are slow to compile and to run without -O
            utils/Binary.hs) echo "-funbox-strict-fields -O" ;;
            main/BinIface.hs|utils/FastMutInt.lhs) echo "-O" ;;
            # Generated parsers
            main/ParsePkgConf.hs|parser/Parser.hs) echo "-fno-warn-incomplete-patterns" ;;
            parser/Lexer.hs) echo "-funbox-strict-fields" ;;
            # CSE can common up top-level IORefs
            compMan/CompManager.lhs|main/CmdLineOpts.lhs|main/DriverFlags.hs|main/DriverMkDepend.hs|main/DriverPipeline.hs|main/DriverState.hs|main/DriverUtil.hs|main/Finder.lhs|main/SysTools.lhs) echo "-fno-cse" ;;
            # Includes the primop tables, which the recompilation check does not see
            prelude/PrimOp.lhs) echo "-no-recomp" ;;
          esac
        }
        while read -r module path; do
          case "$path" in parser/Parser.hs) moduleOptFlags=-Onot ;; *) moduleOptFlags="${optFlags}" ;; esac
          dir=$(dirname "$path")
          ${ghc} +RTS -K50M -RTS "-B$NIX_BUILD_TOP/topdir" -v1 -C \
            -cpp -fglasgow-exts -I. -IcodeGen -InativeGen -Iparser -DOMIT_NATIVE_CODEGEN \
            '-#include' '"hschooks.h"' -recomp $importDirs $moduleOptFlags $(moduleFlags "$path") \
            -o "${stage}/$dir/$module.hc" -ohi "${stage}/$dir/$module.hi" "$path"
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

      inherit src;

      __structuredAttrs = true;
      strictDeps = true;

      buildInputs = [ gmp ];

      buildPhase = ''
        runHook preBuild

        ulimit -s hard
        cflags="-std=gnu89 -O -w -fno-pie -DNO_REGS -DUSE_MINIINTERPRETER -D__GLASGOW_HASKELL__=602
                -Ighc/includes -Ighc/compiler/parser -Ighc/compiler -Ilibraries/base/include"
        mkdir obj bin
        for hcFile in $(cd ${hc}/${stage} && find . -name '*.hc' | sort); do
          cc -c -x c $cflags -fwrapv -include ghc/includes/Stg.h \
            "${hc}/${stage}/$hcFile" -o "obj/$(echo "''${hcFile#./}" | tr / _ | sed 's/\.hc$//').o"
        done
        cc -c $cflags ghc/compiler/parser/hschooks.c -o obj/c_hschooks.o
        cc -c $cflags ghc/compiler/cbits/rawSystem.c -o obj/c_rawSystem.o

        # The -u symbols of the rts package's extra_ld_opts
        undefinedSymbols=$(grep -o '"-u", "[A-Za-z_0-9]*"' ${chainFiles}/stage2/topdir/package.conf | sed 's/"-u", "\(.*\)"/-u \1/')
        cc -no-pie -o bin/ghc obj/*.o -L${haskell98} -L${base}/lib -L${rts}/lib \
          -lHShaskell98 -lHSbase -lHSbase_cbits -lHSrts -lm -lgmp -ldl $undefinedSymbols

        ${mkTopdir haskell98}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        install -D bin/ghc "$out/bin/ghc"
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
