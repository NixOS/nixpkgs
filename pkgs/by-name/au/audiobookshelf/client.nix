{
  src,
  version,
  routerBasePath,

  buildNpmPackage,
  nodejs,
}:
buildNpmPackage {
  pname = "audiobookshelf-client";
  inherit src version nodejs;

  sourceRoot = "${src.name}/client";

  npmDepsHash = "sha256-JcONKjgoReajl4KqrnjzTj5WMYdu4s6dGka274Kq51o=";

  env.ROUTER_BASE_PATH = routerBasePath;

  npmRebuildFlags = [ "--ignore-scripts" ];

  npmBuildScript = "generate";

  installPhase = ''
    runHook preInstall
    cp -r dist "$out"
    runHook postInstall
  '';
}
