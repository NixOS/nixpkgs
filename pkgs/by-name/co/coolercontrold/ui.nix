{
  buildNpmPackage,
  coolercontrold,
}:

buildNpmPackage (finalAttrs: {
  inherit (coolercontrold) version src;

  pname = "coolercontrol-ui";

  __structuredAttrs = true;

  npmDepsHash = "sha256-SZi3ctWUZYV3y6DorwZl9c7irNBZtn5Jm/aJTsNWsEw=";

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    npm run test:unit -- run

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    cp -r dist $out

    runHook postInstall
  '';

  npmDepsFetcherVersion = 2;

  sourceRoot = "${finalAttrs.src.name}/coolercontrol-ui";

  meta = {
    inherit (coolercontrold.meta)
      homepage
      changelog
      license
      maintainers
      platforms
      ;
    description = "Web interface for the CoolerControl daemon";
  };
})
