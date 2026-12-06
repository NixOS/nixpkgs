{
  buildNpmPackage,
  legejo,
}:
buildNpmPackage (finalAttrs: {
  pname = "legejo-web";
  inherit (legejo) version src;

  sourceRoot = "${finalAttrs.src.name}/web";

  npmDepsHash = "sha256-ijq1tIbpc81ar5OtPWarvjBwT4CLQu8s5qLisfAgDTE=";

  installPhase = ''
    cp -r build $out
  '';

  meta = legejo.meta // {
    description = "web frontend dependency for legejo";
  };
})
