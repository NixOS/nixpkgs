{
  buildNpmPackage,
  legejo,
}:
buildNpmPackage (finalAttrs: {
  pname = "legejo-web";
  inherit (legejo) version src;

  sourceRoot = "${finalAttrs.src.name}/web";

  npmDepsHash = "sha256-NkivCOohVf0ZR1WmqjgOPbqbOP6xjQJ56TjpK4M7v3w=";

  installPhase = ''
    cp -r build $out
  '';

  meta = legejo.meta // {
    description = "web frontend dependency for legejo";
  };
})
