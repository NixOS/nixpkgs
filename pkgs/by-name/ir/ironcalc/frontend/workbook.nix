{
  buildNpmPackage,
  ironcalc,
}:
buildNpmPackage {
  pname = "ironcalc-workbook";
  inherit (ironcalc) version src;
  sourceRoot = "source";

  postPatch = ''
    cd webapp/IronCalc
    chmod -R u+w ../../..
    mkdir -p ../../bindings/wasm/pkg
    echo '{"name": "@ironcalc/wasm", "version": "${ironcalc.version}"}' > ../../bindings/wasm/pkg/package.json
  '';

  npmDepsHash = "sha256-5mmIdqR2nGhjKO4Omx9HdKSUSzg4PmUl4Bv1ay+nLyw=";

  preConfigure = ''
    cp -rv ${ironcalc.wasm}/. ../../bindings/wasm/pkg/
  '';

  buildPhase = ''
    npm run build
  '';

  installPhase = ''
    mkdir -p $out
    cp -r . $out
  '';

  __structuredAttrs = true;
  strictDeps = true;

  meta = ironcalc.meta // {
    description = "Ironcalc frontend workbook package";
  };
}
