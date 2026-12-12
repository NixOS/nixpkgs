# Stage 3 presented as an installed compiler, for GHC 6.2.2's own build system.
# bin/ghc wraps stage 3 with its topdir and a side package.conf, and
# bin/ghc-pkg is GHC 6.2.2's ghc-pkg compiled by stage 3.  The side
# package.conf holds parsec, which genprimopcode needs, and the empty packages
# unix, lang, util, text and data, which 6.2.2's own utilities name.
{
  lib,
  stdenv,
  makeBinaryWrapper,
  versionCheckHook,
  chainFiles,
  gmp,
  tree,
  stage3,
  chainMeta,
}:

let
  # ghc-pkg's Main.hs includes ghc/includes/config.h from the configured tree
  ghcPkgSrc = "${tree}/ghc/utils/ghc-pkg";

  # The chain was built and verified non-PIE, and the patched runtime's fixed
  # heap address (rts/patches/0003-mblock-map-window.patch) was picked to sit
  # between a non-PIE executable with its C heap and the mmap area.  Nixpkgs'
  # compilers default to PIE, and the wrapped ghc calls gcc itself for .hc
  # files and links, so the flags go through the cc wrapper's variables.
  nonPie = {
    NIX_CFLAGS_COMPILE = "-fno-pie";
    NIX_CFLAGS_LINK = "-no-pie";
  };
in
stdenv.mkDerivation {
  pname = "ghc-6.2.2-boot";
  version = "6.2.2";

  inherit (tree) src;

  unpackPhase = ''
    runHook preUnpack

    tar xjf "$src" --strip-components=2 ghc-6.2.2/libraries/parsec

    runHook postUnpack
  '';

  sourceRoot = "parsec";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ makeBinaryWrapper ];
  buildInputs = [ gmp ];
  nativeInstallCheckInputs = [ versionCheckHook ];

  env = nonPie;

  buildPhase = ''
    runHook preBuild

    ulimit -s unlimited
    ghc() { ${lib.getExe stage3} -B${stage3}/topdir -v1 "$@"; }
    mkdir ghc-pkg-obj parsec-obj parsec-hi
    ghc --make -cpp -DPKG_TOOL -DWANT_PRETTY -O -I${ghcPkgSrc} -i${ghcPkgSrc} \
      -odir ghc-pkg-obj -hidir ghc-pkg-obj -o ghc-pkg ${ghcPkgSrc}/Main.hs
    ghc --make -O -fglasgow-exts -package-name parsec -odir parsec-obj -hidir parsec-hi \
      Text/ParserCombinators/Parsec.hs Text/ParserCombinators/Parsec/*.hs
    find parsec-obj -name '*.o' | sort | xargs ar rcs libHSparsec.a

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -D ghc-pkg "$out/libexec/ghc-pkg"
    mkdir -p "$out/libraries"
    cp -r parsec-hi "$out/libraries/parsec"
    install -Dm644 -t "$out/libraries/parsec" libHSparsec.a
    sh ${chainFiles}/tools/side-package-conf.sh "$out" > "$out/package.conf"
    makeWrapper ${lib.getExe stage3} "$out/bin/ghc" \
      --add-flags "-B${stage3}/topdir -package-conf $out/package.conf"
    makeWrapper "$out/libexec/ghc-pkg" "$out/bin/ghc-pkg" \
      --add-flags "-f ${stage3}/topdir/package.conf -f $out/package.conf"

    runHook postInstall
  '';

  doInstallCheck = true;

  versionCheckProgramArg = "--numeric-version";

  passthru = { inherit nonPie; };

  meta = chainMeta // {
    description = "GHC 6.2.2's stage 3 compiler set up as an installed compiler, for 6.2.2's own build";
    license = lib.licenses.bsd3;
    mainProgram = "ghc";
  };
}
