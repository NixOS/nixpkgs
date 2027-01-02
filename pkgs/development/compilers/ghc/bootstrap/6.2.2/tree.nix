# GHC 6.2.2's source tree in the shape MicroHs compiles: the tarball with the
# patch series applied, configured for an unregisterised build on the host
# platform, with the parsers and primop tables regenerated and config.h
# completed.
{
  lib,
  stdenv,
  runCommand,
  runCommandCC,
  fetchurl,
  perl,
  python3Minimal,
  chainFiles,
  mhs,
  mhsRuntime,
  cpphs,
  happy,
  chainMeta,
}:

let
  inherit (stdenv.hostPlatform.parsed) cpu kernel;
  platform = "${cpu.name}-unknown-${kernel.name}";

  src = fetchurl {
    url = "https://downloads.haskell.org/~ghc/6.2.2/ghc-6.2.2-src.tar.bz2";
    hash = "sha256-oP5+uNRH8l+8YWzbziu04DlhqITCw3lp0eI1iLWIqFI=";
  };

  # parser/Lexer.hs as shipped (alex 2.0 output), its Addr# tables decoded into
  # boxed arrays.  No alex exists before GHC 6.2.2 is built.
  lexer =
    runCommand "ghc-6.2.2-Lexer.hs"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [ python3Minimal ];
      }
      ''
        tar xjf ${src} --strip-components=4 ghc-6.2.2/ghc/compiler/parser/Lexer.hs
        python3 ${chainFiles}/tools/convert-lexer.py Lexer.hs "$out"
      '';

  # The three happy grammars, with the portable template, then the fix-ups that
  # make happy 1.19.5's output acceptable to GHC 6.2.2
  parsers =
    runCommand "ghc-6.2.2-parsers"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [ happy ];
      }
      ''
        grammars="main/ParsePkgConf parser/ParserCore parser/Parser"
        tar xjf ${src} --strip-components=3 $(for grammar in $grammars; do echo "ghc-6.2.2/ghc/compiler/$grammar.y"; done)
        for grammar in $grammars; do
          mkdir -p "$out/$(dirname "$grammar")"
          happy "$grammar.y" -o "$out/$grammar.hs"
          sh ${chainFiles}/tools/fix-generated-parsers.sh "$out/$grammar.hs"
        done
      '';

  # genprimopcode compiled by MicroHs, with its Parsec import served by a shim.
  # The C goes through a file of a fixed name, since `mhs -o` with a binary
  # compiles a temporary file whose random name stays in the symbol table.
  genprimopcode =
    runCommandCC "ghc-6.2.2-genprimopcode"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [
          mhs
          cpphs
        ];
        meta.mainProgram = "genprimopcode";
      }
      ''
        tar xjf ${src} --strip-components=4 ghc-6.2.2/ghc/utils/genprimopcode/Main.hs
        patch -s Main.hs ${chainFiles}/tools/genprimopcode-Main.hs.patch
        cp ${chainFiles}/shims/Parsec.hs Parsec.hs
        mhs -XCPP -i. -i${chainFiles}/shims-h98 Main -ogenprimopcode.c
        cc -w -O1 -I${mhsRuntime} -I${mhsRuntime}/unix \
          ${mhsRuntime}/main.c ${mhsRuntime}/eval.c genprimopcode.c -lm -o genprimopcode
        install -D genprimopcode "$out/bin/genprimopcode"
      '';

  # The tarball with the patch series applied, configured, with the headers
  # ghc/includes/Makefile generates
  configured = stdenv.mkDerivation {
    pname = "ghc-6.2.2-configured";
    version = "6.2.2";
    inherit src;

    # Haskell source that clang preprocesses as GNU cpp does.  6.2.2's
    # configure predates AArch64 and RISC-V, and knows FreeBSD only on Alpha
    # and i386.
    patches = [
      ./clang-cpp.patch
    ]
    ++ lib.optional (
      stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isRiscV64
    ) ./configure-aarch64-riscv64.patch
    ++ lib.optional stdenv.hostPlatform.isFreeBSD ./configure-x86_64-freebsd.patch;

    prePatch = ''
      appendToVar patches ${chainFiles}/patches/*.patch
    '';

    __structuredAttrs = true;
    strictDeps = true;

    nativeBuildInputs = [ perl ];

    configurePhase = ''
      runHook preConfigure

      sh ./configure --enable-hc-boot --enable-hc-boot-unregisterised \
        --host=${platform} --build=${platform} --target=${platform}
      make -C ghc/includes config.h

      runHook postConfigure
    '';

    # -std=gnu89 for the 2004 C, as in the rest of the chain: under C99
    # semantics the extern inline functions of Stg.h's headers, deRefStablePtr
    # and GMP's, get external definitions that refer to the runtime and to GMP,
    # which the generators do not link
    buildPhase = ''
      runHook preBuild

      for header in DerivedConstants:mkDerivedConstants NativeDefs:mkNativeHdr; do
        generator=''${header#*:}
        cc -std=gnu89 -O2 -w -include stdio.h -DNO_REGS -DUSE_MINIINTERPRETER -Ighc/includes \
          "ghc/includes/$generator.c" -o "$generator"
        "./$generator" > "ghc/includes/''${header%:*}.h"
        rm "$generator"
      done

      runHook postBuild
    '';

    # config.log records the random names of the C compiler's temporary files
    installPhase = ''
      runHook preInstall

      rm config.log
      cp -a . "$out"

      runHook postInstall
    '';

    meta = chainMeta // {
      description = "GHC 6.2.2's source tree with the bootstrap patches applied, configured";
      license = lib.licenses.bsd3;
    };
  };

  # prelude/primops.txt and the ten tables ghc/compiler/Makefile makes from it.
  # Only cpphs --noline --strip reproduces the shipped primops.txt.
  primops =
    runCommand "ghc-6.2.2-primops"
      {
        __structuredAttrs = true;
        strictDeps = true;
        nativeBuildInputs = [
          cpphs
          genprimopcode
        ];
      }
      ''
        ghcDir=${configured}/ghc
        mkdir "$out"
        cpphs --noline --strip "-I$ghcDir/includes" "$ghcDir/compiler/prelude/primops.txt.pp" > "$out/primops.txt"
        for pair in data-decl:data-decl primop-tag:tag primop-list:list \
                    has-side-effects:has-side-effects out-of-line:out-of-line \
                    commutable:commutable needs-wrapper:needs-wrapper can-fail:can-fail \
                    strictness:strictness primop-primop-info:primop-info; do
          genprimopcode --"''${pair%%:*}" < "$out/primops.txt" > "$out/primop-''${pair##*:}.hs-incl"
        done
      '';

  # main/Config.hs, as the compiler Makefile's rule writes it
  config =
    runCommandCC "ghc-6.2.2-config-hs"
      {
        __structuredAttrs = true;
        strictDeps = true;
      }
      ''
        sh ${chainFiles}/tools/config-hs.sh ${configured} ${chainFiles}/gen/config-hs.mk "$out"
      '';

  # The HTYPE_* defines that configure's K&R probes no longer produce under
  # gcc 14 and later
  htypes =
    runCommandCC "ghc-6.2.2-htypes.h"
      {
        __structuredAttrs = true;
        strictDeps = true;
      }
      ''
        cc -O -w -o gen-htypes ${chainFiles}/tools/gen-htypes.c
        ./gen-htypes > "$out"
      '';
in
runCommand "ghc-6.2.2-tree"
  {
    __structuredAttrs = true;
    strictDeps = true;

    passthru = {
      inherit
        src
        genprimopcode
        parsers
        primops
        config
        ;
    };

    meta = chainMeta // {
      description = "GHC 6.2.2's configured source tree with the generated sources MicroHs needs";
      license = lib.licenses.bsd3;
    };
  }
  ''
    cp -a ${configured} "$out"
    chmod -R u+w "$out"
    compilerDir="$out/ghc/compiler"
    cp ${primops}/* "$compilerDir/prelude/"
    cp -r --no-preserve=mode ${parsers}/. "$compilerDir/"
    cp ${lexer} "$compilerDir/parser/Lexer.hs"

    # The HTYPE_* defines go before the include guard's #endif
    configHeader="$out/ghc/includes/config.h"
    { sed '$d' "$configHeader"; cat ${htypes}; printf '\n#endif /* __FPTOOLS_CONFIG_H__ */\n'; } > config.h
    mv config.h "$configHeader"

    ln -s ../../utils/ghc-pkg "$compilerDir/utils/ghc-pkg"
  ''
