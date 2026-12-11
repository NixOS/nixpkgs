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

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-mx2THzujOqlHtQhX4xYOguDiL7ld6oQMWyTOaYyvw6A=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-mx2THzujOqlHtQhX4xYOguDiL7ld6oQMWyTOaYyvw6A=";
=======
  npmDepsHash = "sha256-JcONKjgoReajl4KqrnjzTj5WMYdu4s6dGka274Kq51o=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-JcONKjgoReajl4KqrnjzTj5WMYdu4s6dGka274Kq51o=";
=======
  npmDepsHash = "sha256-mx2THzujOqlHtQhX4xYOguDiL7ld6oQMWyTOaYyvw6A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  env.ROUTER_BASE_PATH = routerBasePath;

  npmRebuildFlags = [ "--ignore-scripts" ];

  npmBuildScript = "generate";

  installPhase = ''
    runHook preInstall
    cp -r dist "$out"
    runHook postInstall
  '';
}
